-- =====================================================================
-- 07_plsql.sql (D07 bagian PL/SQL) - Trigger, prosedur, fungsi, cursor, exception
-- Kode error aplikasi:
--   -20001 jumlah tamu melebihi kapasitas meja
--   -20002 tanggal reservasi di masa lalu
--   -20003 transisi status tidak valid (status akhir tidak boleh berubah)
--   -20004 meja tidak aktif
--   -20005 menu tidak tersedia
--   -20010 meja sudah dipesan pada tanggal+slot tersebut
--   -20011 pelanggan/meja/slot tidak ditemukan (pelanggaran FK)
--   -20012 reservasi tidak dapat dibatalkan pada status saat ini
-- =====================================================================
SET DEFINE OFF
SET SERVEROUTPUT ON

PROMPT === TRIGGER 1: validasi reservasi (kapasitas, meja aktif, tanggal) ===
CREATE OR REPLACE TRIGGER trg_res_validate
BEFORE INSERT OR UPDATE OF table_id, party_size, reservation_date ON reservation
FOR EACH ROW
DECLARE
  v_cap    dining_table.capacity%TYPE;
  v_active dining_table.is_active%TYPE;
BEGIN
  SELECT capacity, is_active INTO v_cap, v_active
    FROM dining_table WHERE table_id = :NEW.table_id;

  IF :NEW.party_size > v_cap THEN
    RAISE_APPLICATION_ERROR(-20001,
      'Jumlah tamu ' || :NEW.party_size || ' melebihi kapasitas meja (' || v_cap || ')');
  END IF;
  IF v_active = 'N' THEN
    RAISE_APPLICATION_ERROR(-20004, 'Meja tidak aktif');
  END IF;
  IF INSERTING AND :NEW.reservation_date < TRUNC(SYSDATE) THEN
    RAISE_APPLICATION_ERROR(-20002, 'Tanggal reservasi tidak boleh di masa lalu');
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    NULL;  -- meja tidak ada: biarkan FOREIGN KEY yang melaporkan ORA-02291
END trg_res_validate;
/

PROMPT === TRIGGER 2: alur status (status akhir tidak boleh diubah) ===
CREATE OR REPLACE TRIGGER trg_res_status_flow
BEFORE UPDATE OF status ON reservation
FOR EACH ROW
BEGIN
  IF :OLD.status IN ('COMPLETED','CANCELLED','NO_SHOW') AND :NEW.status <> :OLD.status THEN
    RAISE_APPLICATION_ERROR(-20003,
      'Status ' || :OLD.status || ' adalah status akhir dan tidak dapat diubah ke ' || :NEW.status);
  END IF;
END trg_res_status_flow;
/

PROMPT === TRIGGER 3: audit perubahan status reservasi ===
CREATE OR REPLACE TRIGGER trg_res_audit
AFTER INSERT OR UPDATE OF status OR DELETE ON reservation
FOR EACH ROW
BEGIN
  IF INSERTING THEN
    INSERT INTO audit_log (table_name, action, record_id, old_value, new_value)
    VALUES ('RESERVATION', 'INSERT', :NEW.reservation_id, NULL, :NEW.status);
  ELSIF UPDATING THEN
    IF NVL(:OLD.status, '#') <> NVL(:NEW.status, '#') THEN
      INSERT INTO audit_log (table_name, action, record_id, old_value, new_value)
      VALUES ('RESERVATION', 'UPDATE', :NEW.reservation_id, :OLD.status, :NEW.status);
    END IF;
  ELSE
    INSERT INTO audit_log (table_name, action, record_id, old_value, new_value)
    VALUES ('RESERVATION', 'DELETE', :OLD.reservation_id, :OLD.status, NULL);
  END IF;
END trg_res_audit;
/

PROMPT === TRIGGER 4: snapshot harga menu + cek ketersediaan saat pre-order ===
CREATE OR REPLACE TRIGGER trg_item_price
BEFORE INSERT ON reservation_item
FOR EACH ROW
DECLARE
  v_price  menu_item.price%TYPE;
  v_avail  menu_item.is_available%TYPE;
BEGIN
  SELECT price, is_available INTO v_price, v_avail FROM menu_item WHERE menu_id = :NEW.menu_id;
  IF v_avail = 'N' THEN
    RAISE_APPLICATION_ERROR(-20005, 'Menu tidak tersedia');
  END IF;
  :NEW.unit_price := v_price;   -- harga dibekukan saat pemesanan (tidak ikut berubah bila harga menu naik)
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    NULL;  -- menu tidak ada: FOREIGN KEY yang melaporkan
END trg_item_price;
/

PROMPT === FUNCTION: total pre-order sebuah reservasi ===
CREATE OR REPLACE FUNCTION fn_preorder_total (p_reservation_id IN NUMBER) RETURN NUMBER IS
  v_total NUMBER;
BEGIN
  SELECT NVL(SUM(quantity * unit_price), 0) INTO v_total
    FROM reservation_item WHERE reservation_id = p_reservation_id;
  RETURN v_total;
END fn_preorder_total;
/

PROMPT === FUNCTION: apakah meja tersedia pada tanggal + slot? (1 = ya, 0 = tidak) ===
CREATE OR REPLACE FUNCTION fn_table_available (
  p_table_id IN NUMBER, p_slot_id IN NUMBER, p_date IN DATE) RETURN NUMBER IS
  v_cnt NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_cnt FROM reservation
   WHERE table_id = p_table_id AND slot_id = p_slot_id
     AND reservation_date = TRUNC(p_date)
     AND status NOT IN ('CANCELLED','NO_SHOW');
  RETURN CASE WHEN v_cnt = 0 THEN 1 ELSE 0 END;
END fn_table_available;
/

PROMPT === PROCEDURE: buat reservasi dengan exception handling ===
CREATE OR REPLACE PROCEDURE sp_make_reservation (
  p_customer_id    IN  NUMBER,
  p_table_id       IN  NUMBER,
  p_slot_id        IN  NUMBER,
  p_date           IN  DATE,
  p_party_size     IN  NUMBER,
  p_note           IN  VARCHAR2 DEFAULT NULL,
  p_reservation_id OUT NUMBER
) IS
  e_fk_violation EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_fk_violation, -2291);
BEGIN
  INSERT INTO reservation (customer_id, table_id, slot_id, reservation_date, party_size, special_request)
  VALUES (p_customer_id, p_table_id, p_slot_id, TRUNC(p_date), p_party_size, p_note)
  RETURNING reservation_id INTO p_reservation_id;
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(-20010, 'Meja sudah dipesan pada tanggal dan slot tersebut');
  WHEN e_fk_violation THEN
    RAISE_APPLICATION_ERROR(-20011, 'Pelanggan, meja, atau slot tidak ditemukan');
END sp_make_reservation;
/

PROMPT === PROCEDURE: batalkan reservasi + tandai deposit REFUNDED ===
CREATE OR REPLACE PROCEDURE sp_cancel_reservation (p_reservation_id IN NUMBER) IS
BEGIN
  UPDATE reservation SET status = 'CANCELLED'
   WHERE reservation_id = p_reservation_id AND status IN ('PENDING','CONFIRMED');
  IF SQL%ROWCOUNT = 0 THEN
    RAISE_APPLICATION_ERROR(-20012, 'Reservasi tidak ditemukan atau tidak dapat dibatalkan');
  END IF;
  UPDATE payment SET payment_status = 'REFUNDED'
   WHERE reservation_id = p_reservation_id AND payment_type = 'DEPOSIT' AND payment_status = 'PAID';
END sp_cancel_reservation;
/

PROMPT === PROCEDURE + CURSOR eksplisit berparameter: laporan harian ===
CREATE OR REPLACE PROCEDURE sp_daily_report (p_date IN DATE) IS
  CURSOR c_res (cp_date DATE) IS
    SELECT r.reservation_id, b.branch_name, t.table_no, s.slot_label, c.full_name, r.party_size, r.status
      FROM reservation r
      JOIN dining_table t ON t.table_id  = r.table_id
      JOIN branch b       ON b.branch_id = t.branch_id
      JOIN time_slot s    ON s.slot_id   = r.slot_id
      JOIN customer c     ON c.customer_id = r.customer_id
     WHERE r.reservation_date = TRUNC(cp_date)
     ORDER BY b.branch_name, s.slot_id, t.table_no;
  v_row c_res%ROWTYPE;
  v_n   PLS_INTEGER := 0;
BEGIN
  DBMS_OUTPUT.PUT_LINE('LAPORAN RESERVASI ' || TO_CHAR(p_date, 'DD-MM-YYYY'));
  OPEN c_res(p_date);
  LOOP
    FETCH c_res INTO v_row;
    EXIT WHEN c_res%NOTFOUND;
    v_n := v_n + 1;
    DBMS_OUTPUT.PUT_LINE(RPAD(v_row.branch_name, 18) || RPAD(v_row.table_no, 5) ||
                         RPAD(v_row.slot_label, 16) || RPAD(v_row.full_name, 20) ||
                         LPAD(v_row.party_size, 3) || '  ' || v_row.status);
  END LOOP;
  CLOSE c_res;
  DBMS_OUTPUT.PUT_LINE('Total: ' || v_n || ' reservasi');
END sp_daily_report;
/

PROMPT === PROCEDURE + CURSOR FOR UPDATE: tandai NO_SHOW untuk reservasi lampau yang masih aktif ===
CREATE OR REPLACE PROCEDURE sp_mark_no_show (p_updated OUT NUMBER) IS
  CURSOR c_late IS
    SELECT reservation_id FROM reservation
     WHERE reservation_date < TRUNC(SYSDATE) AND status IN ('PENDING','CONFIRMED')
       FOR UPDATE OF status;
BEGIN
  p_updated := 0;
  FOR rec IN c_late LOOP
    UPDATE reservation SET status = 'NO_SHOW' WHERE CURRENT OF c_late;
    p_updated := p_updated + 1;
  END LOOP;
END sp_mark_no_show;
/

PROMPT === Cek kompilasi: harus tidak ada error ===
SELECT object_name, object_type, status
  FROM user_objects
 WHERE object_type IN ('TRIGGER','PROCEDURE','FUNCTION') AND object_name <> 'SP_TEST_LOG'
 ORDER BY object_type, object_name;
SELECT name, type, line, text FROM user_errors ORDER BY name, sequence;

PROMPT === DEMO valid & tidak valid (transaksi di-ROLLBACK agar seed kanonik) ===
DECLARE
  v_id NUMBER;
BEGIN
  DBMS_OUTPUT.PUT_LINE('--- [VALID] sp_make_reservation');
  sp_make_reservation(1, 4, 4, ADD_MONTHS(TRUNC(SYSDATE), 6), 4, 'PLSQL-demo', v_id);
  DBMS_OUTPUT.PUT_LINE('Reservasi dibuat, id = ' || v_id);

  BEGIN
    DBMS_OUTPUT.PUT_LINE('--- [TIDAK VALID] meja sama, tanggal+slot sama');
    sp_make_reservation(2, 4, 4, ADD_MONTHS(TRUNC(SYSDATE), 6), 3, NULL, v_id);
  EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Ditolak: ' || SQLERRM);
  END;

  BEGIN
    DBMS_OUTPUT.PUT_LINE('--- [TIDAK VALID] tamu melebihi kapasitas (meja 1 kapasitas 2, tamu 5)');
    sp_make_reservation(2, 1, 1, ADD_MONTHS(TRUNC(SYSDATE), 6), 5, NULL, v_id);
  EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Ditolak: ' || SQLERRM);
  END;

  BEGIN
    DBMS_OUTPUT.PUT_LINE('--- [TIDAK VALID] pelanggan tidak ada');
    sp_make_reservation(999999, 1, 1, ADD_MONTHS(TRUNC(SYSDATE), 6), 2, NULL, v_id);
  EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Ditolak: ' || SQLERRM);
  END;

  DBMS_OUTPUT.PUT_LINE('--- fn_preorder_total(reservasi 1) = ' || fn_preorder_total(1));   -- harapan 320000
  DBMS_OUTPUT.PUT_LINE('--- fn_table_available(meja 4, slot 4, +6 bulan) = ' ||
                       fn_table_available(4, 4, ADD_MONTHS(TRUNC(SYSDATE), 6)));            -- harapan 0
  sp_cancel_reservation(v_id);
  DBMS_OUTPUT.PUT_LINE('--- setelah dibatalkan, tersedia lagi = ' ||
                       fn_table_available(4, 4, ADD_MONTHS(TRUNC(SYSDATE), 6)));            -- harapan 1
  ROLLBACK;
END;
/

EXEC sp_daily_report(DATE '2026-11-27')
