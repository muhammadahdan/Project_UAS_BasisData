-- =====================================================================
-- 09_tests.sql (D08 - Test harness otomatis)
-- Setiap test case mencatat ID, kategori, deskripsi, expected, ACTUAL (diambil
-- langsung dari Oracle saat dijalankan), dan status PASS/FAIL/SKIPPED ke tabel
-- TEST_RESULT. Perubahan data selama uji di-ROLLBACK, log hasil tetap tersimpan
-- (autonomous transaction) sehingga uji dapat diulang dan hasilnya reprodusibel.
-- Prasyarat: 01..08 sudah dijalankan berurutan pada skema yang sama.
-- =====================================================================
SET DEFINE OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 250
SET PAGESIZE 200

-- Agar 09 aman dijalankan berulang (tanpa ORA-00955 / bentrok PK)
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE test_result PURGE';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

PROMPT === PRE-FLIGHT: objek dari 07 harus VALID; bila ada baris di bawah, perbaiki dulu (kirim ke Claude) ===
SELECT object_name, object_type, status FROM user_objects WHERE status <> 'VALID';
SELECT name, type, line, text FROM user_errors ORDER BY name, sequence;
SELECT 'reservasi=' || (SELECT COUNT(*) FROM reservation) || ', audit_log=' || (SELECT COUNT(*) FROM audit_log)
       || ', trigger aktif=' || (SELECT COUNT(*) FROM user_triggers WHERE status='ENABLED') AS kondisi_awal FROM dual;

CREATE TABLE test_result (
  tc_id       VARCHAR2(20)  NOT NULL,
  category    VARCHAR2(30)  NOT NULL,
  description VARCHAR2(250) NOT NULL,
  expected    VARCHAR2(200),
  actual      VARCHAR2(400),
  status      VARCHAR2(8)   NOT NULL,
  run_at      TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
  CONSTRAINT pk_test_result PRIMARY KEY (tc_id),
  CONSTRAINT ck_test_status CHECK (status IN ('PASS','FAIL','SKIPPED'))
);

CREATE OR REPLACE PROCEDURE sp_test_log (
  p_id VARCHAR2, p_cat VARCHAR2, p_desc VARCHAR2, p_exp VARCHAR2, p_act VARCHAR2, p_status VARCHAR2
) IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  DELETE FROM test_result WHERE tc_id = p_id;
  INSERT INTO test_result (tc_id, category, description, expected, actual, status)
  VALUES (p_id, p_cat, p_desc, p_exp, SUBSTR(p_act, 1, 400), p_status);
  COMMIT;
END sp_test_log;
/

DECLARE
  c_future CONSTANT VARCHAR2(60) := 'ADD_MONTHS(TRUNC(SYSDATE),6)';
  v_n      NUMBER;
  v_n2     NUMBER;
  v_id     NUMBER;
  v_txt    VARCHAR2(400);

  -- ------- helper -------
  FUNCTION cnt (p_sql VARCHAR2) RETURN NUMBER IS
    v NUMBER;
  BEGIN
    EXECUTE IMMEDIATE p_sql INTO v;
    RETURN v;
  END;

  FUNCTION dml (p_sql VARCHAR2) RETURN NUMBER IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    RETURN SQL%ROWCOUNT;
  END;

  PROCEDURE chk (p_id VARCHAR2, p_cat VARCHAR2, p_desc VARCHAR2, p_exp VARCHAR2, p_act VARCHAR2) IS
  BEGIN
    sp_test_log(p_id, p_cat, p_desc, p_exp, p_act, CASE WHEN p_exp = p_act THEN 'PASS' ELSE 'FAIL' END);
  END;

  PROCEDURE skip (p_id VARCHAR2, p_cat VARCHAR2, p_desc VARCHAR2, p_why VARCHAR2) IS
  BEGIN
    sp_test_log(p_id, p_cat, p_desc, '-', p_why, 'SKIPPED');
  END;

  -- uji negatif: pernyataan HARUS gagal dengan SQLCODE tertentu
  PROCEDURE neg (p_id VARCHAR2, p_cat VARCHAR2, p_desc VARCHAR2, p_sql VARCHAR2, p_code NUMBER) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    sp_test_log(p_id, p_cat, p_desc, 'SQLCODE=' || p_code, 'tidak ada error (seharusnya ditolak)', 'FAIL');
  EXCEPTION WHEN OTHERS THEN
    sp_test_log(p_id, p_cat, p_desc, 'SQLCODE=' || p_code,
                'SQLCODE=' || SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 120),
                CASE WHEN SQLCODE = p_code THEN 'PASS' ELSE 'FAIL' END);
  END;

  PROCEDURE reset_data IS
  BEGIN
    ROLLBACK;
  END;
BEGIN
  --------------------------------------------------------------------
  -- A. CONSTRAINT (NOT NULL / UNIQUE / CHECK) - negatif
  --------------------------------------------------------------------
  neg('TC-C01','CONSTRAINT','NOT NULL: nama pelanggan kosong ditolak',
      q'[INSERT INTO customer(full_name,email,phone) VALUES (NULL,'x1@example.com','081200099001')]', -1400);
  neg('TC-C02','CONSTRAINT','UNIQUE: email pelanggan duplikat ditolak',
      q'[INSERT INTO customer(full_name,email,phone) VALUES ('Dup','andi.pratama@example.com','081200099002')]', -1);
  neg('TC-C03','CONSTRAINT','CHECK: loyalty_tier di luar daftar ditolak',
      q'[INSERT INTO customer(full_name,email,phone,loyalty_tier) VALUES ('T','x3@example.com','081200099003','PLATINUM')]', -2290);
  neg('TC-C04','CONSTRAINT','CHECK: format email salah ditolak',
      q'[INSERT INTO customer(full_name,email,phone) VALUES ('T','bukan-email','081200099004')]', -2290);
  neg('TC-C05','CONSTRAINT','CHECK: nomor telepon berisi huruf ditolak',
      q'[INSERT INTO customer(full_name,email,phone) VALUES ('T','x5@example.com','08abc')]', -2290);
  neg('TC-C06','CONSTRAINT','CHECK: harga menu <= 0 ditolak',
      q'[UPDATE menu_item SET price = 0 WHERE menu_id = 1]', -2290);
  neg('TC-C07','CONSTRAINT','CHECK: party_size = 0 ditolak',
      'INSERT INTO reservation(customer_id,table_id,slot_id,reservation_date,party_size) VALUES (1,4,1,' || c_future || ',0)', -2290);
  neg('TC-C08','CONSTRAINT','CHECK: nominal pembayaran negatif ditolak',
      q'[INSERT INTO payment(reservation_id,amount,payment_type,method) VALUES (20,-5,'DEPOSIT','QRIS')]', -2290);
  neg('TC-C09','CONSTRAINT','CHECK: status reservasi tidak dikenal ditolak',
      q'[UPDATE reservation SET status = 'SELESAI' WHERE reservation_id = 20]', -2290);
  reset_data;

  --------------------------------------------------------------------
  -- B. RELASI (FK, PK komposit, aturan double booking, CASCADE)
  --------------------------------------------------------------------
  neg('TC-R01','RELASI','FK: reservasi dengan pelanggan tidak ada ditolak',
      'INSERT INTO reservation(customer_id,table_id,slot_id,reservation_date,party_size) VALUES (999999,4,1,' || c_future || ',2)', -2291);
  neg('TC-R02','RELASI','FK: hapus pelanggan yang punya reservasi ditolak',
      'DELETE FROM customer WHERE customer_id = 1', -2292);
  neg('TC-R03','RELASI','FK: hapus cabang yang punya meja ditolak',
      'DELETE FROM branch WHERE branch_id = 1', -2292);
  neg('TC-R04','RELASI','PK komposit: menu yang sama dua kali pada satu reservasi ditolak',
      'INSERT INTO reservation_item(reservation_id,menu_id,quantity,unit_price) SELECT reservation_id,menu_id,1,1 FROM reservation_item WHERE ROWNUM = 1', -1);

  v_n := dml('INSERT INTO reservation(customer_id,table_id,slot_id,reservation_date,party_size,special_request) VALUES (1,4,4,' || c_future || ',4,''TC-R05'')');
  chk('TC-R05','RELASI','Positif: reservasi pertama meja 4 slot 4 berhasil (1 baris)', '1', TO_CHAR(v_n));
  neg('TC-R06','RELASI','Aturan bisnis: double booking meja+slot+tanggal ditolak (unique index fungsional)',
      'INSERT INTO reservation(customer_id,table_id,slot_id,reservation_date,party_size) VALUES (2,4,4,' || c_future || ',3)', -1);
  v_n := dml(q'[UPDATE reservation SET status='CANCELLED' WHERE special_request='TC-R05']');
  v_n2 := dml('INSERT INTO reservation(customer_id,table_id,slot_id,reservation_date,party_size,special_request) VALUES (2,4,4,' || c_future || ',3,''TC-R07'')');
  chk('TC-R07','RELASI','Positif: slot yang dibatalkan dapat dipesan ulang (indeks parsial mengabaikan CANCELLED)', '1', TO_CHAR(v_n2));
  reset_data;

  v_n := dml('INSERT INTO reservation(customer_id,table_id,slot_id,reservation_date,party_size,special_request) VALUES (1,4,1,' || c_future || ',2,''TC-R08'')');
  v_n := dml(q'[INSERT INTO reservation_item(reservation_id,menu_id,quantity,unit_price) SELECT reservation_id,5,2,1 FROM reservation WHERE special_request='TC-R08']');
  v_n := dml(q'[DELETE FROM reservation WHERE special_request='TC-R08']');
  chk('TC-R08','RELASI','ON DELETE CASCADE: menghapus reservasi ikut menghapus item pre-order (sisa item = 0)',
      '0', TO_CHAR(cnt('SELECT COUNT(*) FROM reservation_item ri WHERE NOT EXISTS (SELECT 1 FROM reservation r WHERE r.reservation_id = ri.reservation_id)')));
  reset_data;

  --------------------------------------------------------------------
  -- C. DML / DQL
  --------------------------------------------------------------------
  chk('TC-D01','DML-DQL','Jumlah baris seed per tabel (branch|slot|meja|pelanggan|kategori|menu|reservasi|item|bayar)',
      '3|5|15|12|5|20|34|65|22',
      cnt('SELECT COUNT(*) FROM branch') || '|' || cnt('SELECT COUNT(*) FROM time_slot') || '|' ||
      cnt('SELECT COUNT(*) FROM dining_table') || '|' || cnt('SELECT COUNT(*) FROM customer') || '|' ||
      cnt('SELECT COUNT(*) FROM menu_category') || '|' || cnt('SELECT COUNT(*) FROM menu_item') || '|' ||
      cnt('SELECT COUNT(*) FROM reservation') || '|' || cnt('SELECT COUNT(*) FROM reservation_item') || '|' ||
      cnt('SELECT COUNT(*) FROM payment'));
  chk('TC-D02','DML-DQL','BQ1: reservasi cabang Kemang (JOIN 3 tabel)', '14',
      TO_CHAR(cnt('SELECT COUNT(*) FROM reservation r JOIN dining_table t ON t.table_id=r.table_id WHERE t.branch_id = 1')));
  chk('TC-D03','DML-DQL','BQ5: total pembayaran PAID seluruh cabang', '5407000',
      TO_CHAR(cnt(q'[SELECT SUM(amount) FROM payment WHERE payment_status='PAID']')));
  chk('TC-D04','DML-DQL','BQ3 (HAVING): pelanggan dengan >= 3 reservasi', '6',
      TO_CHAR(cnt('SELECT COUNT(*) FROM (SELECT customer_id FROM reservation GROUP BY customer_id HAVING COUNT(*) >= 3)')));
  chk('TC-D05','DML-DQL','BQ7 (anti-join): meja yang belum pernah dipesan', '3',
      TO_CHAR(cnt('SELECT COUNT(*) FROM dining_table t LEFT JOIN reservation r ON r.table_id=t.table_id WHERE r.reservation_id IS NULL')));
  chk('TC-D06','DML-DQL','BQ9 (subquery): pelanggan di atas rata-rata pembayaran', '3',
      TO_CHAR(cnt(q'[SELECT COUNT(*) FROM (SELECT r.customer_id FROM payment p JOIN reservation r ON r.reservation_id=p.reservation_id WHERE p.payment_status='PAID' GROUP BY r.customer_id HAVING SUM(p.amount) > (SELECT AVG(s) FROM (SELECT SUM(p2.amount) s FROM payment p2 JOIN reservation r2 ON r2.reservation_id=p2.reservation_id WHERE p2.payment_status='PAID' GROUP BY r2.customer_id)))]')));
  chk('TC-D07','DML-DQL','Integritas: tidak ada item pre-order yatim (tanpa reservasi)', '0',
      TO_CHAR(cnt('SELECT COUNT(*) FROM reservation_item ri LEFT JOIN reservation r ON r.reservation_id=ri.reservation_id WHERE r.reservation_id IS NULL')));
  chk('TC-D08','DML-DQL','Integritas: tidak ada reservasi yang melebihi kapasitas meja', '0',
      TO_CHAR(cnt('SELECT COUNT(*) FROM reservation r JOIN dining_table t ON t.table_id=r.table_id WHERE r.party_size > t.capacity')));
  v_n := dml(q'[UPDATE customer SET loyalty_tier='GOLD' WHERE customer_id = 1]');
  chk('TC-D09','DML-DQL','UPDATE satu pelanggan mempengaruhi tepat 1 baris', '1', TO_CHAR(v_n));
  v_n2 := cnt('SELECT COUNT(*) FROM reservation_item WHERE reservation_id = 1');
  v_n  := dml('DELETE FROM reservation_item WHERE reservation_id = 1');
  chk('TC-D10','DML-DQL','DELETE item pre-order reservasi 1 menghapus semua barisnya', TO_CHAR(v_n2), TO_CHAR(v_n));
  reset_data;

  --------------------------------------------------------------------
  -- D. TRANSAKSI / PEMULIHAN
  --------------------------------------------------------------------
  v_n := cnt('SELECT COUNT(*) FROM reservation');
  v_id := dml('INSERT INTO reservation(customer_id,table_id,slot_id,reservation_date,party_size,special_request) VALUES (1,4,2,' || c_future || ',2,''TC-T01'')');
  ROLLBACK;
  chk('TC-T01','TRANSAKSI','ROLLBACK membatalkan INSERT (jumlah reservasi kembali 34)', TO_CHAR(v_n), TO_CHAR(cnt('SELECT COUNT(*) FROM reservation')));

  v_id := dml('INSERT INTO reservation(customer_id,table_id,slot_id,reservation_date,party_size,special_request) VALUES (1,4,2,' || c_future || ',2,''TC-T02a'')');
  SAVEPOINT sp_t2;
  v_id := dml('INSERT INTO reservation(customer_id,table_id,slot_id,reservation_date,party_size,special_request) VALUES (2,4,3,' || c_future || ',2,''TC-T02b'')');
  ROLLBACK TO SAVEPOINT sp_t2;
  chk('TC-T02','TRANSAKSI','ROLLBACK TO SAVEPOINT hanya membatalkan INSERT kedua (tersisa 1 baris TC-T02*)', '1',
      TO_CHAR(cnt(q'[SELECT COUNT(*) FROM reservation WHERE special_request LIKE 'TC-T02%']')));
  reset_data;

  SAVEPOINT sp_t3;
  v_n  := dml(q'[UPDATE reservation SET status='CONFIRMED' WHERE reservation_id = 20]');
  v_n2 := dml(q'[INSERT INTO payment(reservation_id,amount,payment_type,method) VALUES (20,100000,'DEPOSIT','QRIS')]');
  ROLLBACK TO SAVEPOINT sp_t3;
  chk('TC-T03','TRANSAKSI','Atomisitas: status + pembayaran dibatalkan bersama (reservasi 20 tetap PENDING | payment tetap 22)', '1|22',
      cnt(q'[SELECT COUNT(*) FROM reservation WHERE reservation_id=20 AND status='PENDING']') || '|' || cnt('SELECT COUNT(*) FROM payment'));
  reset_data;

  v_n := dml('DELETE FROM payment');
  ROLLBACK;
  chk('TC-T04','PEMULIHAN','Skenario pemulihan: DELETE seluruh payment lalu ROLLBACK memulihkan 22 baris', '22',
      TO_CHAR(cnt('SELECT COUNT(*) FROM payment')));

  --------------------------------------------------------------------
  -- E. VIEW
  --------------------------------------------------------------------
  chk('TC-V01','VIEW','JOIN VIEW v_reservation_detail memuat seluruh 34 reservasi', '34',
      TO_CHAR(cnt('SELECT COUNT(*) FROM v_reservation_detail')));
  chk('TC-V02','VIEW','Aggregate VIEW v_branch_revenue: total = total PAID', '5407000',
      TO_CHAR(cnt('SELECT SUM(total_pendapatan) FROM v_branch_revenue')));
  v_n := dml(q'[UPDATE v_active_reservation SET status='CONFIRMED' WHERE reservation_id = 20]');
  chk('TC-V03','VIEW','Positif: UPDATE lewat VIEW updatable (PENDING->CONFIRMED) 1 baris', '1', TO_CHAR(v_n));
  neg('TC-V04','VIEW','WITH CHECK OPTION: ubah baris keluar dari filter VIEW ditolak',
      q'[UPDATE v_active_reservation SET status='COMPLETED' WHERE reservation_id = 20]', -1402);
  neg('TC-V05','VIEW','WITH READ ONLY: UPDATE pada v_reservation_detail ditolak',
      q'[UPDATE v_reservation_detail SET status='CANCELLED' WHERE reservation_id = 20]', -42399);
  neg('TC-V06','VIEW','VIEW agregat/join: INSERT ditolak (ORA-01779, hasil observasi Oracle 26ai)',
      q'[INSERT INTO v_branch_revenue(branch_id,branch_name) VALUES (99,'X')]', -1779);
  v_n := dml(q'[UPDATE v_customer_basic SET loyalty_tier='SILVER' WHERE customer_id = 1]');
  chk('TC-V07','VIEW','Positif: simple VIEW v_customer_basic dapat di-UPDATE (1 baris)', '1', TO_CHAR(v_n));
  chk('TC-V08','VIEW','Privasi: v_customer_basic tidak memuat kolom EMAIL/PHONE', '0',
      TO_CHAR(cnt(q'[SELECT COUNT(*) FROM user_tab_columns WHERE table_name='V_CUSTOMER_BASIC' AND column_name IN ('EMAIL','PHONE')]')));
  reset_data;

  --------------------------------------------------------------------
  -- F. TRIGGER / EXCEPTION / PL-SQL
  --------------------------------------------------------------------
  neg('TC-G01','TRIGGER','Trigger: tamu 7 > kapasitas meja 1 (2) ditolak (ORA-20001)',
      'INSERT INTO reservation(customer_id,table_id,slot_id,reservation_date,party_size) VALUES (1,1,1,' || c_future || ',7)', -20001);
  neg('TC-G02','TRIGGER','Trigger: reservasi bertanggal lampau ditolak (ORA-20002)',
      'INSERT INTO reservation(customer_id,table_id,slot_id,reservation_date,party_size) VALUES (1,4,1,TRUNC(SYSDATE)-1,2)', -20002);
  neg('TC-G03','TRIGGER','Trigger: status akhir COMPLETED tidak boleh kembali PENDING (ORA-20003)',
      q'[UPDATE reservation SET status='PENDING' WHERE reservation_id = 1]', -20003);
  v_n := dml(q'[UPDATE dining_table SET is_active='N' WHERE table_id = 4]');
  neg('TC-G04','TRIGGER','Trigger: meja tidak aktif tidak dapat dipesan (ORA-20004)',
      'INSERT INTO reservation(customer_id,table_id,slot_id,reservation_date,party_size) VALUES (1,4,1,' || c_future || ',2)', -20004);
  reset_data;
  v_n := dml(q'[UPDATE menu_item SET is_available='N' WHERE menu_id = 1]');
  neg('TC-G05','TRIGGER','Trigger: menu tidak tersedia tidak dapat dipesan (ORA-20005)',
      'INSERT INTO reservation_item(reservation_id,menu_id,quantity) VALUES (20,1,1)', -20005);
  reset_data;

  v_n  := cnt('SELECT COUNT(*) FROM audit_log');
  v_n2 := dml(q'[UPDATE reservation SET status='CONFIRMED' WHERE reservation_id = 20]');
  chk('TC-G06','TRIGGER','Trigger audit: perubahan status menambah tepat 1 baris audit_log', TO_CHAR(v_n + 1),
      TO_CHAR(cnt('SELECT COUNT(*) FROM audit_log')));
  reset_data;

  v_n := dml('INSERT INTO reservation(customer_id,table_id,slot_id,reservation_date,party_size,special_request) VALUES (1,4,1,' || c_future || ',2,''TC-G07'')');
  v_n := dml(q'[INSERT INTO reservation_item(reservation_id,menu_id,quantity) SELECT reservation_id,1,2 FROM reservation WHERE special_request='TC-G07']');
  v_n := dml(q'[UPDATE menu_item SET price = 99000 WHERE menu_id = 1]');
  chk('TC-G07','TRIGGER','Trigger harga: unit_price dibekukan 28000 walau harga menu naik jadi 99000', '28000',
      TO_CHAR(cnt(q'[SELECT ri.unit_price FROM reservation_item ri JOIN reservation r ON r.reservation_id=ri.reservation_id WHERE r.special_request='TC-G07']')));
  reset_data;

  -- PL/SQL: prosedur dan fungsi
  BEGIN
    sp_make_reservation(1, 4, 4, ADD_MONTHS(TRUNC(SYSDATE), 6), 4, 'TC-P01', v_id);
    chk('TC-P01','PLSQL','sp_make_reservation valid mengembalikan id reservasi (NOT NULL)', '1', CASE WHEN v_id IS NOT NULL THEN '1' ELSE '0' END);
  EXCEPTION WHEN OTHERS THEN
    chk('TC-P01','PLSQL','sp_make_reservation valid mengembalikan id reservasi (NOT NULL)', '1', 'error ' || SQLERRM);
  END;

  BEGIN
    sp_make_reservation(2, 4, 4, ADD_MONTHS(TRUNC(SYSDATE), 6), 3, NULL, v_n);
    chk('TC-P02','PLSQL','sp_make_reservation duplikat ditolak (ORA-20010)', 'SQLCODE=-20010', 'tidak ada error');
  EXCEPTION WHEN OTHERS THEN
    chk('TC-P02','PLSQL','sp_make_reservation duplikat ditolak (ORA-20010)', 'SQLCODE=-20010', 'SQLCODE=' || SQLCODE);
  END;

  BEGIN
    sp_make_reservation(999999, 1, 1, ADD_MONTHS(TRUNC(SYSDATE), 6), 2, NULL, v_n);
    chk('TC-P03','PLSQL','sp_make_reservation pelanggan tidak ada ditolak (ORA-20011)', 'SQLCODE=-20011', 'tidak ada error');
  EXCEPTION WHEN OTHERS THEN
    chk('TC-P03','PLSQL','sp_make_reservation pelanggan tidak ada ditolak (ORA-20011)', 'SQLCODE=-20011', 'SQLCODE=' || SQLCODE);
  END;

  BEGIN
    sp_cancel_reservation(1);
    chk('TC-P04','PLSQL','sp_cancel_reservation pada reservasi COMPLETED ditolak (ORA-20012)', 'SQLCODE=-20012', 'tidak ada error');
  EXCEPTION WHEN OTHERS THEN
    chk('TC-P04','PLSQL','sp_cancel_reservation pada reservasi COMPLETED ditolak (ORA-20012)', 'SQLCODE=-20012', 'SQLCODE=' || SQLCODE);
  END;
  reset_data;

  BEGIN
    SELECT MIN(r.reservation_id) INTO v_id
      FROM reservation r JOIN payment p ON p.reservation_id = r.reservation_id
     WHERE r.status = 'CONFIRMED' AND p.payment_type = 'DEPOSIT' AND p.payment_status = 'PAID';
    sp_cancel_reservation(v_id);
    chk('TC-P05','PLSQL','sp_cancel_reservation: status CANCELLED dan deposit ber-status REFUNDED (1|1)', '1|1',
        cnt('SELECT COUNT(*) FROM reservation WHERE reservation_id=' || v_id || q'[ AND status='CANCELLED']') || '|' ||
        LEAST(1, cnt('SELECT COUNT(*) FROM payment WHERE reservation_id=' || v_id || q'[ AND payment_status='REFUNDED']')));
  EXCEPTION WHEN OTHERS THEN
    chk('TC-P05','PLSQL','sp_cancel_reservation: status CANCELLED dan deposit ber-status REFUNDED (1|1)', '1|1', 'error ' || SQLERRM);
  END;
  reset_data;

  chk('TC-P06','PLSQL','fn_preorder_total(1) = 320000', '320000', TO_CHAR(fn_preorder_total(1)));
  chk('TC-P07','PLSQL','fn_table_available: meja 4 kosong pada slot 4 enam bulan lagi = 1', '1',
      TO_CHAR(fn_table_available(4, 4, ADD_MONTHS(TRUNC(SYSDATE), 6))));

  -- cursor FOR UPDATE: paksa satu reservasi lampau lalu jalankan sp_mark_no_show
  v_n := dml(q'[UPDATE reservation SET reservation_date = DATE '2020-01-01' WHERE reservation_id = 20]');
  v_n2 := cnt(q'[SELECT COUNT(*) FROM reservation WHERE reservation_date < TRUNC(SYSDATE) AND status IN ('PENDING','CONFIRMED')]');
  sp_mark_no_show(v_n);
  chk('TC-P08','PLSQL','Cursor FOR UPDATE: sp_mark_no_show memproses semua reservasi lampau yang masih aktif', TO_CHAR(v_n2), TO_CHAR(v_n));
  chk('TC-P09','PLSQL','Reservasi 20 (tanggal lampau) berubah menjadi NO_SHOW', '1',
      TO_CHAR(cnt(q'[SELECT COUNT(*) FROM reservation WHERE reservation_id=20 AND status='NO_SHOW']')));
  reset_data;

  --------------------------------------------------------------------
  -- G. KEAMANAN (privilege) - dicatat SKIPPED bila hak akses tidak tersedia
  --------------------------------------------------------------------
  v_n := cnt(q'[SELECT COUNT(*) FROM role_tab_privs WHERE role = 'ROLE_RESTO_KASIR']');
  IF v_n = 0 THEN
    skip('TC-S01','KEAMANAN','Kasir hanya punya SELECT+INSERT pada PAYMENT', 'Role belum ada / hak CREATE ROLE tidak tersedia (lihat 08_security.sql)');
    skip('TC-S02','KEAMANAN','Kasir TIDAK punya DELETE pada tabel manapun', 'Role belum ada / hak CREATE ROLE tidak tersedia');
    skip('TC-S03','KEAMANAN','Viewer tidak punya akses ke tabel dasar', 'Role belum ada / hak CREATE ROLE tidak tersedia');
  ELSE
    chk('TC-S01','KEAMANAN','Kasir hanya punya SELECT+INSERT pada PAYMENT', '2',
        TO_CHAR(cnt(q'[SELECT COUNT(*) FROM role_tab_privs WHERE role='ROLE_RESTO_KASIR' AND table_name='PAYMENT' AND privilege IN ('SELECT','INSERT')]')));
    chk('TC-S02','KEAMANAN','Kasir TIDAK punya DELETE pada tabel manapun', '0',
        TO_CHAR(cnt(q'[SELECT COUNT(*) FROM role_tab_privs WHERE role='ROLE_RESTO_KASIR' AND privilege='DELETE']')));
    chk('TC-S03','KEAMANAN','Viewer tidak punya akses langsung ke tabel dasar (hanya VIEW)', '0',
        TO_CHAR(cnt(q'[SELECT COUNT(*) FROM role_tab_privs WHERE role='ROLE_RESTO_VIEWER' AND table_name IN ('CUSTOMER','RESERVATION','PAYMENT')]')));
  END IF;

  --------------------------------------------------------------------
  -- H. DEPLOYMENT / SMOKE TEST
  --------------------------------------------------------------------
  chk('TC-DEP01','DEPLOYMENT','10 tabel inti terbentuk', '10',
      TO_CHAR(cnt(q'[SELECT COUNT(*) FROM user_tables WHERE table_name IN ('CUSTOMER','BRANCH','DINING_TABLE','TIME_SLOT','MENU_CATEGORY','MENU_ITEM','RESERVATION','RESERVATION_ITEM','PAYMENT','AUDIT_LOG')]')));
  chk('TC-DEP02','DEPLOYMENT','4 VIEW terbentuk', '4',
      TO_CHAR(cnt(q'[SELECT COUNT(*) FROM user_views WHERE view_name IN ('V_CUSTOMER_BASIC','V_ACTIVE_RESERVATION','V_RESERVATION_DETAIL','V_BRANCH_REVENUE')]')));
  chk('TC-DEP03','DEPLOYMENT','4 trigger aktif (ENABLED)', '4',
      TO_CHAR(cnt(q'[SELECT COUNT(*) FROM user_triggers WHERE status='ENABLED' AND trigger_name IN ('TRG_RES_VALIDATE','TRG_RES_STATUS_FLOW','TRG_RES_AUDIT','TRG_ITEM_PRICE')]')));
  chk('TC-DEP04','DEPLOYMENT','4 prosedur + 2 fungsi terbentuk', '6',
      TO_CHAR(cnt(q'[SELECT COUNT(*) FROM user_objects WHERE object_name IN ('SP_MAKE_RESERVATION','SP_CANCEL_RESERVATION','SP_DAILY_REPORT','SP_MARK_NO_SHOW','FN_PREORDER_TOTAL','FN_TABLE_AVAILABLE')]')));
  chk('TC-DEP05','DEPLOYMENT','Tidak ada objek INVALID setelah deployment', '0',
      TO_CHAR(cnt(q'[SELECT COUNT(*) FROM user_objects WHERE status = 'INVALID']')));
  chk('TC-DEP06','DEPLOYMENT','Unique index fungsional aturan double booking ada', '1',
      TO_CHAR(cnt(q'[SELECT COUNT(*) FROM user_indexes WHERE index_name='UX_RES_ACTIVE_SLOT' AND uniqueness='UNIQUE']')));
  chk('TC-DEP07','DEPLOYMENT','Seed kanonik tidak berubah setelah seluruh uji (reservasi=34, payment=22, audit_log=0)', '34|22|0',
      cnt('SELECT COUNT(*) FROM reservation') || '|' || cnt('SELECT COUNT(*) FROM payment') || '|' || cnt('SELECT COUNT(*) FROM audit_log'));

  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('BLOK UJI BERHENTI: ' || SQLERRM);
  DBMS_OUTPUT.PUT_LINE(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE);
END;
/

PROMPT ===================== HASIL PENGUJIAN =====================
COLUMN tc_id       FORMAT A10
COLUMN category    FORMAT A12
COLUMN description FORMAT A78 WORD_WRAPPED
COLUMN expected    FORMAT A24
COLUMN actual      FORMAT A44 WORD_WRAPPED
COLUMN status      FORMAT A8
SELECT tc_id, category, description, expected, actual, status FROM test_result ORDER BY tc_id;

PROMPT ===================== RINGKASAN =====================
SELECT status, COUNT(*) AS jumlah FROM test_result GROUP BY status ORDER BY status;
SELECT category, COUNT(*) AS jumlah, SUM(CASE WHEN status='PASS' THEN 1 ELSE 0 END) AS lulus
  FROM test_result GROUP BY category ORDER BY category;

PROMPT === Hanya yang GAGAL (kirim kolom ini bila minta bantuan) ===
SELECT tc_id, expected, actual FROM test_result WHERE status = 'FAIL' ORDER BY tc_id;
