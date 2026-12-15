-- =====================================================================
-- 05_transaction_view.sql (D06 - Transaksi dan VIEW)
-- Bagian A: COMMIT / ROLLBACK / SAVEPOINT dengan bukti sebelum-sesudah
-- Bagian B: VIEW simple / join / aggregate, updatable, WITH CHECK OPTION,
--           WITH READ ONLY, dan DROP VIEW
-- =====================================================================
SET DEFINE OFF
SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

PROMPT ##################### BAGIAN A - TRANSAKSI #####################
PROMPT === A1. ROLLBACK penuh: pemesanan dibatalkan sebelum konfirmasi ===
SELECT COUNT(*) AS reservasi_awal FROM reservation;                    -- 34

INSERT INTO reservation (customer_id, table_id, slot_id, reservation_date, party_size, special_request)
VALUES (1, 4, 3, ADD_MONTHS(TRUNC(SYSDATE), 6), 4, 'TRX-A1');
SELECT COUNT(*) AS reservasi_setelah_insert FROM reservation;          -- 35
ROLLBACK;
SELECT COUNT(*) AS reservasi_setelah_rollback FROM reservation;        -- 34

PROMPT === A2. SAVEPOINT: dua reservasi dalam satu transaksi, yang kedua dibatalkan sebagian ===
INSERT INTO reservation (customer_id, table_id, slot_id, reservation_date, party_size, special_request)
VALUES (2, 4, 3, ADD_MONTHS(TRUNC(SYSDATE), 6), 4, 'TRX-A2-pertama');
SAVEPOINT sp_setelah_pertama;

INSERT INTO reservation (customer_id, table_id, slot_id, reservation_date, party_size, special_request)
VALUES (3, 4, 4, ADD_MONTHS(TRUNC(SYSDATE), 6), 4, 'TRX-A2-kedua');
SELECT special_request FROM reservation WHERE special_request LIKE 'TRX-A2%' ORDER BY special_request;  -- 2 baris

ROLLBACK TO SAVEPOINT sp_setelah_pertama;
SELECT special_request FROM reservation WHERE special_request LIKE 'TRX-A2%' ORDER BY special_request;  -- 1 baris (pertama)

PROMPT === A3. COMMIT: menyimpan reservasi pertama secara permanen ===
COMMIT;
ROLLBACK;  -- tidak berpengaruh karena sudah di-COMMIT
SELECT special_request FROM reservation WHERE special_request LIKE 'TRX-A2%';  -- tetap 1 baris

PROMPT === A4. Pemulihan data uji: bersihkan baris demo agar seed kanonik ===
DELETE FROM reservation WHERE special_request LIKE 'TRX-A2%';
COMMIT;
SELECT COUNT(*) AS reservasi_akhir FROM reservation;                   -- 34

PROMPT === A5. Transaksi atomik pembayaran: UPDATE status + INSERT payment harus sukses bersama ===
SAVEPOINT sp_bayar;
UPDATE reservation SET status = 'CONFIRMED' WHERE reservation_id = 20;
INSERT INTO payment (reservation_id, amount, payment_type, method) VALUES (20, 100000, 'DEPOSIT', 'QRIS');
SELECT r.reservation_id, r.status, p.amount, p.payment_status
  FROM reservation r JOIN payment p ON p.reservation_id = r.reservation_id
 WHERE r.reservation_id = 20 AND p.payment_status = 'PAID';
ROLLBACK TO SAVEPOINT sp_bayar;   -- gagal di tengah jalan -> keduanya dibatalkan
SELECT reservation_id, status FROM reservation WHERE reservation_id = 20;   -- kembali PENDING
ROLLBACK;

PROMPT ##################### BAGIAN B - VIEW #####################
PROMPT === B1. SIMPLE VIEW updatable (pelanggan tanpa kolom kontak sensitif) ===
CREATE OR REPLACE VIEW v_customer_basic AS
SELECT customer_id, full_name, loyalty_tier FROM customer;

SELECT * FROM v_customer_basic WHERE customer_id = 1;
UPDATE v_customer_basic SET loyalty_tier = 'GOLD' WHERE customer_id = 1;      -- updatable: berhasil
SELECT * FROM v_customer_basic WHERE customer_id = 1;
SELECT loyalty_tier FROM customer WHERE customer_id = 1;                      -- tabel dasar ikut berubah
ROLLBACK;

PROMPT === B2. SIMPLE VIEW + WITH CHECK OPTION (hanya reservasi aktif) ===
CREATE OR REPLACE VIEW v_active_reservation AS
SELECT reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status
  FROM reservation
 WHERE status IN ('PENDING','CONFIRMED')
  WITH CHECK OPTION CONSTRAINT ck_v_active_res;

PROMPT -- Positif: PENDING -> CONFIRMED lewat VIEW tetap memenuhi filter
UPDATE v_active_reservation SET status = 'CONFIRMED' WHERE reservation_id = 20;
SELECT reservation_id, status FROM reservation WHERE reservation_id = 20;
ROLLBACK;

PROMPT -- Negatif: mengubah menjadi COMPLETED keluar dari filter VIEW -> ORA-01402
UPDATE v_active_reservation SET status = 'COMPLETED' WHERE reservation_id = 20;
ROLLBACK;

PROMPT === B3. JOIN VIEW (detail reservasi lengkap, read only) ===
CREATE OR REPLACE VIEW v_reservation_detail AS
SELECT r.reservation_id, r.reservation_date, s.slot_label, r.status, r.party_size,
       c.full_name AS customer_name, b.branch_name, t.table_no, t.capacity, t.area
  FROM reservation r
  JOIN customer c     ON c.customer_id = r.customer_id
  JOIN dining_table t ON t.table_id    = r.table_id
  JOIN branch b       ON b.branch_id   = t.branch_id
  JOIN time_slot s    ON s.slot_id     = r.slot_id
  WITH READ ONLY;

SELECT * FROM v_reservation_detail WHERE reservation_date = DATE '2026-12-20' OR reservation_id = 20 ORDER BY reservation_id;
PROMPT -- Negatif: DML pada VIEW WITH READ ONLY -> ORA-42399
UPDATE v_reservation_detail SET status = 'CANCELLED' WHERE reservation_id = 20;

PROMPT === B4. AGGREGATE VIEW (pendapatan per cabang, read only) ===
CREATE OR REPLACE VIEW v_branch_revenue AS
SELECT b.branch_id, b.branch_name,
       COUNT(DISTINCT r.reservation_id) AS jml_reservasi_berbayar,
       SUM(p.amount)                    AS total_pendapatan
  FROM payment p
  JOIN reservation r  ON r.reservation_id = p.reservation_id
  JOIN dining_table t ON t.table_id       = r.table_id
  JOIN branch b       ON b.branch_id      = t.branch_id
 WHERE p.payment_status = 'PAID'
 GROUP BY b.branch_id, b.branch_name
  WITH READ ONLY;

SELECT * FROM v_branch_revenue ORDER BY total_pendapatan DESC;        -- total seluruh cabang = 5.407.000
PROMPT -- Negatif: INSERT ke VIEW agregat -> ORA-01799
INSERT INTO v_branch_revenue (branch_id, branch_name) VALUES (99, 'X');

PROMPT === B5. Metadata VIEW dan DROP VIEW ===
SELECT view_name, read_only FROM user_views
 WHERE view_name IN ('V_CUSTOMER_BASIC','V_ACTIVE_RESERVATION','V_RESERVATION_DETAIL','V_BRANCH_REVENUE')
 ORDER BY view_name;

SELECT column_name, updatable, insertable, deletable
  FROM user_updatable_columns WHERE table_name = 'V_ACTIVE_RESERVATION' ORDER BY column_name;

-- Hanya VIEW demo yang dihapus; tiga VIEW lain dipertahankan untuk pengujian (09_tests.sql)
DROP VIEW v_customer_basic;
SELECT COUNT(*) AS v_customer_basic_masih_ada FROM user_views WHERE view_name = 'V_CUSTOMER_BASIC';   -- 0
-- Dibuat ulang agar objek konsisten dengan dokumen dan uji deployment
CREATE OR REPLACE VIEW v_customer_basic AS
SELECT customer_id, full_name, loyalty_tier FROM customer;
