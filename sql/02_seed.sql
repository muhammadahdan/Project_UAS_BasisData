-- =====================================================================
-- INF209 Basis Data - UAS 2025/2026 Genap | Proyek MejaKita (Reservasi Restoran)
-- File : 02_seed.sql  (D04 - Seed data / data uji SINTETIS)
-- Seluruh data bersifat fiktif (tidak ada data pribadi nyata).
-- Hasil generate deterministik (seed=2026) lalu divalidasi: kapasitas meja
-- dan bentrok jadwal sudah diperiksa sebelum dituliskan ke skrip ini.
-- =====================================================================
SET DEFINE OFF
PROMPT === Seed: BRANCH ===
INSERT INTO branch (branch_id, branch_name, city, address, phone, open_time, close_time) VALUES (1, 'MejaKita Kemang', 'Jakarta Selatan', 'Jl. Kemang Raya No. 10', '02100000001', '10:00', '23:00');
INSERT INTO branch (branch_id, branch_name, city, address, phone, open_time, close_time) VALUES (2, 'MejaKita Dago', 'Bandung', 'Jl. Ir. H. Juanda No. 25', '02200000002', '10:00', '23:00');
INSERT INTO branch (branch_id, branch_name, city, address, phone, open_time, close_time) VALUES (3, 'MejaKita BSD', 'Tangerang Selatan', 'Jl. Pahlawan Seribu No. 5', '02100000003', '10:00', '23:00');
PROMPT === Seed: TIME_SLOT ===
INSERT INTO time_slot (slot_id, slot_label, start_time, end_time) VALUES (1, 'Makan Siang 1', '11:00', '13:00');
INSERT INTO time_slot (slot_id, slot_label, start_time, end_time) VALUES (2, 'Makan Siang 2', '13:00', '15:00');
INSERT INTO time_slot (slot_id, slot_label, start_time, end_time) VALUES (3, 'Makan Malam 1', '17:00', '19:00');
INSERT INTO time_slot (slot_id, slot_label, start_time, end_time) VALUES (4, 'Makan Malam 2', '19:00', '21:00');
INSERT INTO time_slot (slot_id, slot_label, start_time, end_time) VALUES (5, 'Makan Malam 3', '21:00', '23:00');
PROMPT === Seed: DINING_TABLE ===
INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES (1, 1, 'T01', 2, 'INDOOR', 'Y');
INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES (2, 1, 'T02', 2, 'OUTDOOR', 'Y');
INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES (3, 1, 'T03', 4, 'INDOOR', 'Y');
INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES (4, 1, 'T04', 6, 'OUTDOOR', 'Y');
INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES (5, 1, 'T05', 8, 'VIP', 'Y');
INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES (6, 2, 'T01', 2, 'INDOOR', 'Y');
INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES (7, 2, 'T02', 2, 'OUTDOOR', 'Y');
INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES (8, 2, 'T03', 4, 'INDOOR', 'Y');
INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES (9, 2, 'T04', 6, 'OUTDOOR', 'Y');
INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES (10, 2, 'T05', 8, 'VIP', 'Y');
INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES (11, 3, 'T01', 2, 'INDOOR', 'Y');
INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES (12, 3, 'T02', 2, 'OUTDOOR', 'Y');
INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES (13, 3, 'T03', 4, 'INDOOR', 'Y');
INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES (14, 3, 'T04', 6, 'OUTDOOR', 'Y');
INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES (15, 3, 'T05', 8, 'VIP', 'Y');
PROMPT === Seed: CUSTOMER ===
INSERT INTO customer (customer_id, full_name, email, phone, loyalty_tier, created_at) VALUES (1, 'Andi Pratama', 'andi.pratama@example.com', '081200000001', 'REGULAR', DATE '2026-09-04');
INSERT INTO customer (customer_id, full_name, email, phone, loyalty_tier, created_at) VALUES (2, 'Siti Rahma', 'siti.rahma@example.com', '081200000002', 'SILVER', DATE '2026-09-07');
INSERT INTO customer (customer_id, full_name, email, phone, loyalty_tier, created_at) VALUES (3, 'Budi Santoso', 'budi.santoso@example.com', '081200000003', 'REGULAR', DATE '2026-09-10');
INSERT INTO customer (customer_id, full_name, email, phone, loyalty_tier, created_at) VALUES (4, 'Dewi Lestari', 'dewi.lestari@example.com', '081200000004', 'GOLD', DATE '2026-09-13');
INSERT INTO customer (customer_id, full_name, email, phone, loyalty_tier, created_at) VALUES (5, 'Rizky Maulana', 'rizky.maulana@example.com', '081200000005', 'REGULAR', DATE '2026-09-16');
INSERT INTO customer (customer_id, full_name, email, phone, loyalty_tier, created_at) VALUES (6, 'Putri Anggraini', 'putri.anggraini@example.com', '081200000006', 'SILVER', DATE '2026-09-19');
INSERT INTO customer (customer_id, full_name, email, phone, loyalty_tier, created_at) VALUES (7, 'Fajar Nugroho', 'fajar.nugroho@example.com', '081200000007', 'REGULAR', DATE '2026-09-22');
INSERT INTO customer (customer_id, full_name, email, phone, loyalty_tier, created_at) VALUES (8, 'Nadia Safira', 'nadia.safira@example.com', '081200000008', 'REGULAR', DATE '2026-09-25');
INSERT INTO customer (customer_id, full_name, email, phone, loyalty_tier, created_at) VALUES (9, 'Agus Setiawan', 'agus.setiawan@example.com', '081200000009', 'REGULAR', DATE '2026-09-28');
INSERT INTO customer (customer_id, full_name, email, phone, loyalty_tier, created_at) VALUES (10, 'Maya Kusuma', 'maya.kusuma@example.com', '081200000010', 'SILVER', DATE '2026-10-01');
INSERT INTO customer (customer_id, full_name, email, phone, loyalty_tier, created_at) VALUES (11, 'Hendra Wijaya', 'hendra.wijaya@example.com', '081200000011', 'REGULAR', DATE '2026-10-04');
INSERT INTO customer (customer_id, full_name, email, phone, loyalty_tier, created_at) VALUES (12, 'Laras Ayu', 'laras.ayu@example.com', '081200000012', 'REGULAR', DATE '2026-10-07');
PROMPT === Seed: MENU_CATEGORY ===
INSERT INTO menu_category (category_id, category_name) VALUES (1, 'Appetizer');
INSERT INTO menu_category (category_id, category_name) VALUES (2, 'Makanan Utama');
INSERT INTO menu_category (category_id, category_name) VALUES (3, 'Minuman');
INSERT INTO menu_category (category_id, category_name) VALUES (4, 'Dessert');
INSERT INTO menu_category (category_id, category_name) VALUES (5, 'Paket Keluarga');
PROMPT === Seed: MENU_ITEM ===
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (1, 1, 'Lumpia Semarang', 28000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (2, 1, 'Tahu Crispy', 22000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (3, 1, 'Salad Gado-Gado', 30000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (4, 1, 'Sup Asparagus Kepiting', 38000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (5, 2, 'Nasi Goreng Kampung', 42000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (6, 2, 'Ayam Bakar Taliwang', 58000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (7, 2, 'Rendang Daging Sapi', 68000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (8, 2, 'Ikan Bakar Jimbaran', 75000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (9, 2, 'Sate Ayam Madura', 45000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (10, 2, 'Gurame Asam Manis', 85000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (11, 3, 'Es Teh Manis', 12000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (12, 3, 'Es Jeruk Segar', 18000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (13, 3, 'Kopi Susu Aren', 25000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (14, 3, 'Jus Alpukat', 24000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (15, 3, 'Wedang Jahe', 15000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (16, 4, 'Es Cendol Durian', 32000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (17, 4, 'Pisang Goreng Keju', 24000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (18, 4, 'Klepon Cake', 28000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (19, 5, 'Paket Keluarga A (4 orang)', 280000, 'Y');
INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES (20, 5, 'Paket Keluarga B (6 orang)', 420000, 'Y');
PROMPT === Seed: RESERVATION ===
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (1, 10, 15, 1, DATE '2026-11-02', 8, 'COMPLETED', NULL, TIMESTAMP '2026-10-24 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (2, 9, 5, 2, DATE '2026-11-03', 6, 'COMPLETED', 'Kursi bayi', TIMESTAMP '2026-10-27 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (3, 10, 5, 1, DATE '2026-11-07', 7, 'COMPLETED', 'Ulang tahun', TIMESTAMP '2026-11-04 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (4, 4, 5, 4, DATE '2026-11-07', 7, 'CANCELLED', 'Anniversary', TIMESTAMP '2026-11-04 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (5, 10, 7, 4, DATE '2026-11-07', 2, 'COMPLETED', 'Kursi bayi', TIMESTAMP '2026-11-04 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (6, 4, 8, 1, DATE '2026-11-13', 1, 'CANCELLED', 'Anniversary', TIMESTAMP '2026-11-04 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (7, 2, 2, 3, DATE '2026-11-13', 1, 'COMPLETED', NULL, TIMESTAMP '2026-11-07 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (8, 4, 3, 4, DATE '2026-11-13', 3, 'COMPLETED', NULL, TIMESTAMP '2026-11-07 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (9, 11, 10, 4, DATE '2026-11-13', 8, 'COMPLETED', NULL, TIMESTAMP '2026-11-08 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (10, 2, 9, 4, DATE '2026-11-14', 6, 'NO_SHOW', NULL, TIMESTAMP '2026-11-10 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (11, 2, 12, 2, DATE '2026-11-22', 2, 'NO_SHOW', 'Tanpa kacang', TIMESTAMP '2026-11-15 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (12, 6, 10, 4, DATE '2026-11-27', 7, 'COMPLETED', 'Dekat jendela', TIMESTAMP '2026-11-19 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (13, 3, 14, 4, DATE '2026-11-27', 4, 'COMPLETED', NULL, TIMESTAMP '2026-11-20 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (14, 1, 10, 2, DATE '2026-12-01', 7, 'COMPLETED', NULL, TIMESTAMP '2026-11-24 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (15, 4, 1, 5, DATE '2026-12-01', 2, 'COMPLETED', 'Meeting keluarga', TIMESTAMP '2026-11-22 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (16, 10, 2, 4, DATE '2026-12-04', 1, 'CANCELLED', NULL, TIMESTAMP '2026-11-26 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (17, 10, 14, 5, DATE '2026-12-04', 6, 'COMPLETED', NULL, TIMESTAMP '2026-11-27 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (18, 6, 2, 5, DATE '2026-12-06', 1, 'COMPLETED', NULL, TIMESTAMP '2026-12-02 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (19, 3, 7, 1, DATE '2026-12-10', 2, 'CONFIRMED', 'Tanpa kacang', TIMESTAMP '2026-12-05 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (20, 9, 9, 4, DATE '2026-12-10', 4, 'PENDING', NULL, TIMESTAMP '2026-12-01 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (21, 4, 14, 4, DATE '2026-12-15', 6, 'CONFIRMED', 'Meeting keluarga', TIMESTAMP '2026-12-10 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (22, 7, 5, 4, DATE '2026-12-16', 8, 'PENDING', NULL, TIMESTAMP '2026-12-09 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (23, 3, 15, 4, DATE '2026-12-27', 6, 'CONFIRMED', 'Meeting keluarga', TIMESTAMP '2026-12-20 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (24, 4, 1, 4, DATE '2026-12-29', 1, 'PENDING', NULL, TIMESTAMP '2026-12-21 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (25, 7, 8, 4, DATE '2027-01-07', 2, 'CONFIRMED', NULL, TIMESTAMP '2026-12-30 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (26, 2, 7, 4, DATE '2027-01-09', 1, 'CONFIRMED', 'Kursi bayi', TIMESTAMP '2027-01-04 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (27, 6, 11, 4, DATE '2027-01-09', 1, 'CONFIRMED', 'Dekat jendela', TIMESTAMP '2027-01-05 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (28, 10, 15, 4, DATE '2027-01-09', 7, 'PENDING', 'Meeting keluarga', TIMESTAMP '2026-12-31 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (29, 4, 3, 3, DATE '2027-01-10', 1, 'CONFIRMED', 'Dekat jendela', TIMESTAMP '2027-01-06 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (30, 8, 7, 4, DATE '2027-01-10', 1, 'CONFIRMED', NULL, TIMESTAMP '2027-01-02 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (31, 10, 2, 5, DATE '2027-01-11', 2, 'PENDING', 'Kursi bayi', TIMESTAMP '2027-01-05 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (32, 2, 2, 3, DATE '2027-01-12', 2, 'CONFIRMED', 'Dekat jendela', TIMESTAMP '2027-01-05 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (33, 9, 11, 4, DATE '2027-01-14', 2, 'PENDING', NULL, TIMESTAMP '2027-01-11 10:00:00');
INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES (34, 4, 3, 3, DATE '2027-01-15', 4, 'CONFIRMED', 'Ulang tahun', TIMESTAMP '2027-01-08 10:00:00');
PROMPT === Seed: RESERVATION_ITEM ===
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (1, 6, 3, 58000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (1, 4, 1, 38000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (1, 17, 3, 24000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (1, 11, 3, 12000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (5, 14, 1, 24000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (5, 1, 1, 28000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (5, 2, 1, 22000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (8, 11, 2, 12000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (8, 15, 2, 15000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (8, 2, 3, 22000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (10, 4, 4, 38000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (10, 12, 3, 18000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (10, 17, 3, 24000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (10, 9, 1, 45000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (11, 1, 2, 28000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (11, 10, 1, 85000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (11, 11, 2, 12000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (12, 19, 3, 280000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (12, 1, 2, 28000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (12, 18, 1, 28000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (13, 6, 1, 58000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (13, 4, 1, 38000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (15, 10, 1, 85000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (15, 1, 2, 28000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (15, 14, 2, 24000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (15, 18, 2, 28000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (17, 8, 4, 75000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (17, 5, 3, 42000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (17, 6, 2, 58000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (17, 1, 2, 28000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (20, 11, 2, 12000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (20, 5, 1, 42000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (20, 3, 3, 30000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (22, 11, 4, 12000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (22, 2, 1, 22000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (22, 1, 2, 28000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (22, 8, 2, 75000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (23, 12, 3, 18000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (23, 8, 3, 75000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (23, 18, 2, 28000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (24, 15, 1, 15000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (24, 16, 1, 32000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (24, 10, 1, 85000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (26, 17, 1, 24000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (26, 14, 1, 24000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (26, 2, 1, 22000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (27, 9, 1, 45000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (27, 5, 1, 42000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (27, 4, 1, 38000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (27, 15, 1, 15000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (28, 18, 1, 28000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (28, 17, 1, 24000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (28, 6, 2, 58000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (29, 18, 1, 28000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (29, 9, 1, 45000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (29, 10, 1, 85000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (30, 18, 1, 28000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (30, 10, 1, 85000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (30, 12, 1, 18000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (31, 1, 1, 28000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (31, 16, 1, 32000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (31, 14, 1, 24000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (31, 6, 2, 58000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (32, 1, 1, 28000);
INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES (32, 4, 2, 38000);
PROMPT === Seed: PAYMENT ===
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (1, 320000, 'FULL', 'CARD', 'PAID', TIMESTAMP '2026-11-02 11:00:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (2, 510000, 'FULL', 'CARD', 'PAID', TIMESTAMP '2026-11-03 13:00:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (3, 595000, 'FULL', 'CARD', 'PAID', TIMESTAMP '2026-11-07 11:00:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (5, 74000, 'FULL', 'CASH', 'PAID', TIMESTAMP '2026-11-07 19:00:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (7, 85000, 'FULL', 'QRIS', 'PAID', TIMESTAMP '2026-11-13 17:00:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (8, 120000, 'FULL', 'TRANSFER', 'PAID', TIMESTAMP '2026-11-13 19:00:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (9, 680000, 'FULL', 'CASH', 'PAID', TIMESTAMP '2026-11-13 19:00:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (10, 100000, 'DEPOSIT', 'QRIS', 'PAID', TIMESTAMP '2026-11-12 09:15:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (11, 100000, 'DEPOSIT', 'TRANSFER', 'PAID', TIMESTAMP '2026-11-20 09:15:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (12, 924000, 'FULL', 'QRIS', 'PAID', TIMESTAMP '2026-11-27 19:00:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (13, 96000, 'FULL', 'QRIS', 'PAID', TIMESTAMP '2026-11-27 19:00:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (14, 595000, 'FULL', 'CASH', 'PAID', TIMESTAMP '2026-12-01 13:00:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (15, 245000, 'FULL', 'QRIS', 'PAID', TIMESTAMP '2026-12-01 21:00:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (17, 598000, 'FULL', 'TRANSFER', 'PAID', TIMESTAMP '2026-12-04 21:00:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (18, 85000, 'FULL', 'TRANSFER', 'PAID', TIMESTAMP '2026-12-06 21:00:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (20, 150000, 'DEPOSIT', 'CARD', 'FAILED', TIMESTAMP '2026-12-05 16:45:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (23, 100000, 'DEPOSIT', 'QRIS', 'PAID', TIMESTAMP '2026-12-24 10:30:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (26, 21000, 'DEPOSIT', 'CARD', 'PAID', TIMESTAMP '2027-01-06 10:30:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (27, 42000, 'DEPOSIT', 'CARD', 'PAID', TIMESTAMP '2027-01-06 10:30:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (29, 47000, 'DEPOSIT', 'QRIS', 'PAID', TIMESTAMP '2027-01-07 10:30:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (30, 39000, 'DEPOSIT', 'TRANSFER', 'PAID', TIMESTAMP '2027-01-07 10:30:00');
INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES (32, 31000, 'DEPOSIT', 'CARD', 'PAID', TIMESTAMP '2027-01-09 10:30:00');
COMMIT;

PROMPT === Verifikasi jumlah baris seed ===
SELECT 'BRANCH' AS tabel, COUNT(*) AS jumlah FROM branch
UNION ALL SELECT 'TIME_SLOT', COUNT(*) FROM time_slot
UNION ALL SELECT 'DINING_TABLE', COUNT(*) FROM dining_table
UNION ALL SELECT 'CUSTOMER', COUNT(*) FROM customer
UNION ALL SELECT 'MENU_CATEGORY', COUNT(*) FROM menu_category
UNION ALL SELECT 'MENU_ITEM', COUNT(*) FROM menu_item
UNION ALL SELECT 'RESERVATION', COUNT(*) FROM reservation
UNION ALL SELECT 'RESERVATION_ITEM', COUNT(*) FROM reservation_item
UNION ALL SELECT 'PAYMENT', COUNT(*) FROM payment;

