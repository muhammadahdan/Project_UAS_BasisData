-- =====================================================================
-- 03_dml.sql (D04 bagian DML) - INSERT, UPDATE, DELETE dengan bukti sebelum-sesudah
-- Seluruh perubahan di file ini DI-ROLLBACK di akhir agar seed tetap kanonik
-- dan hasil uji dapat direproduksi.
-- =====================================================================
SET DEFINE OFF
SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

PROMPT === [INSERT] pelanggan baru + reservasi + pre-order + deposit ===
SELECT COUNT(*) AS jml_customer_sebelum FROM customer;
SELECT COUNT(*) AS jml_reservasi_sebelum FROM reservation;

INSERT INTO customer (full_name, email, phone) VALUES ('Tester Demo', 'tester.demo@example.com', '081299990001');

-- Meja 4 (T04, kapasitas 6, Kemang) tidak pernah dipesan pada seed.
INSERT INTO reservation (customer_id, table_id, slot_id, reservation_date, party_size, special_request)
SELECT customer_id, 4, 4, ADD_MONTHS(TRUNC(SYSDATE), 6), 5, 'Demo DML'
  FROM customer WHERE email = 'tester.demo@example.com';

INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price)
SELECT r.reservation_id, 6, 3, m.price
  FROM reservation r, menu_item m
 WHERE r.special_request = 'Demo DML' AND m.menu_id = 6;

INSERT INTO payment (reservation_id, amount, payment_type, method)
SELECT reservation_id, 50000, 'DEPOSIT', 'QRIS' FROM reservation WHERE special_request = 'Demo DML';

SELECT COUNT(*) AS jml_customer_sesudah FROM customer;
SELECT COUNT(*) AS jml_reservasi_sesudah FROM reservation;

PROMPT === [UPDATE] konfirmasi reservasi, naik tier loyalitas, naikkan harga kategori Minuman 5% ===
SELECT reservation_id, status FROM reservation WHERE special_request = 'Demo DML';
UPDATE reservation SET status = 'CONFIRMED' WHERE special_request = 'Demo DML';
SELECT reservation_id, status FROM reservation WHERE special_request = 'Demo DML';

-- Pelanggan REGULAR dengan >= 3 reservasi COMPLETED naik ke SILVER (UPDATE + subquery)
SELECT loyalty_tier, COUNT(*) AS jml FROM customer GROUP BY loyalty_tier ORDER BY 1;
UPDATE customer c SET loyalty_tier = 'SILVER'
 WHERE loyalty_tier = 'REGULAR'
   AND (SELECT COUNT(*) FROM reservation r
         WHERE r.customer_id = c.customer_id AND r.status = 'COMPLETED') >= 3;
SELECT loyalty_tier, COUNT(*) AS jml FROM customer GROUP BY loyalty_tier ORDER BY 1;

SELECT item_name, price FROM menu_item WHERE category_id = 3 ORDER BY menu_id;
UPDATE menu_item SET price = ROUND(price * 1.05, -2) WHERE category_id = 3;
SELECT item_name, price FROM menu_item WHERE category_id = 3 ORDER BY menu_id;

PROMPT === [DELETE] hapus item pre-order, lalu reservasi demo (anak dulu, baru induk) ===
DELETE FROM reservation_item WHERE reservation_id IN (SELECT reservation_id FROM reservation WHERE special_request = 'Demo DML');
DELETE FROM payment          WHERE reservation_id IN (SELECT reservation_id FROM reservation WHERE special_request = 'Demo DML');
DELETE FROM reservation      WHERE special_request = 'Demo DML';
DELETE FROM customer         WHERE email = 'tester.demo@example.com';
SELECT COUNT(*) AS jml_reservasi_setelah_delete FROM reservation;

PROMPT === ROLLBACK seluruh perubahan demo -> seed kembali kanonik ===
ROLLBACK;
SELECT COUNT(*) AS jml_customer_akhir FROM customer;          -- harapan 12
SELECT COUNT(*) AS jml_reservasi_akhir FROM reservation;      -- harapan 34
