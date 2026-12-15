-- =====================================================================
-- 04_queries.sql (D05 - Portofolio query bisnis)
-- Sembilan pertanyaan bisnis (BQ). Nilai harapan ditulis di komentar dan
-- dihitung dari seed deterministik (lihat laporan D09, Bab Hasil).
-- =====================================================================
SET DEFINE OFF
SET LINESIZE 220
SET PAGESIZE 100
COLUMN branch_name FORMAT A22
COLUMN full_name   FORMAT A22
COLUMN item_name   FORMAT A28
COLUMN slot_label  FORMAT A16

PROMPT === BQ1: Berapa reservasi per cabang dan berapa yang selesai? (JOIN 3 tabel + GROUP BY) ===
-- Harapan: Kemang 14 (6 selesai) | Dago 11 (4) | BSD 9 (3)
SELECT b.branch_name,
       COUNT(*)                                          AS total_reservasi,
       SUM(CASE WHEN r.status = 'COMPLETED' THEN 1 ELSE 0 END) AS selesai
  FROM reservation r
  JOIN dining_table t ON t.table_id  = r.table_id
  JOIN branch b       ON b.branch_id = t.branch_id
 GROUP BY b.branch_name
 ORDER BY total_reservasi DESC;

PROMPT === BQ2: Slot waktu apa yang paling diminati? (JOIN + GROUP BY, tanpa reservasi batal/no-show) ===
-- Harapan: Makan Malam 2 = 16 (teratas)
SELECT s.slot_label, COUNT(*) AS jml_reservasi
  FROM reservation r
  JOIN time_slot s ON s.slot_id = r.slot_id
 WHERE r.status NOT IN ('CANCELLED','NO_SHOW')
 GROUP BY s.slot_label
 ORDER BY jml_reservasi DESC;

PROMPT === BQ3: Pelanggan setia: siapa yang punya minimal 3 reservasi? (GROUP BY + HAVING) ===
-- Harapan: Dewi Lestari 8, Maya Kusuma 7, Siti Rahma 5, lalu tiga pelanggan dengan 3 reservasi
SELECT c.full_name, c.loyalty_tier, COUNT(*) AS jml_reservasi
  FROM customer c
  JOIN reservation r ON r.customer_id = c.customer_id
 GROUP BY c.full_name, c.loyalty_tier
HAVING COUNT(*) >= 3
 ORDER BY jml_reservasi DESC, c.full_name;

PROMPT === BQ4: Meja kapasitas >= 4 di cabang Kemang yang masih kosong 20 Des 2026 slot Makan Malam 2? (subquery NOT EXISTS) ===
-- Harapan: meja id 3, 4, 5
SELECT t.table_id, t.table_no, t.capacity, t.area
  FROM dining_table t
 WHERE t.branch_id = 1
   AND t.capacity >= 4
   AND t.is_active = 'Y'
   AND NOT EXISTS (SELECT 1 FROM reservation r
                    WHERE r.table_id = t.table_id
                      AND r.reservation_date = DATE '2026-12-20'
                      AND r.slot_id = 4
                      AND r.status NOT IN ('CANCELLED','NO_SHOW'))
 ORDER BY t.table_id;

PROMPT === BQ5: Pendapatan terbayar (PAID) per cabang per bulan (JOIN 4 tabel + SUM + TO_CHAR) ===
-- Harapan total seluruh baris = 5.407.000
SELECT b.branch_name,
       TO_CHAR(p.paid_at, 'YYYY-MM') AS bulan,
       SUM(p.amount)                 AS pendapatan
  FROM payment p
  JOIN reservation r  ON r.reservation_id = p.reservation_id
  JOIN dining_table t ON t.table_id       = r.table_id
  JOIN branch b       ON b.branch_id      = t.branch_id
 WHERE p.payment_status = 'PAID'
 GROUP BY b.branch_name, TO_CHAR(p.paid_at, 'YYYY-MM')
 ORDER BY b.branch_name, bulan;

PROMPT === BQ6: Lima menu pre-order terlaris berdasarkan jumlah porsi (JOIN + SUM + FETCH FIRST) ===
-- Harapan: Lumpia Semarang 13 dan Es Teh Manis 13 (seri) di puncak
SELECT m.item_name, c.category_name,
       SUM(ri.quantity)                  AS total_porsi,
       SUM(ri.quantity * ri.unit_price)  AS nilai_penjualan
  FROM reservation_item ri
  JOIN reservation r    ON r.reservation_id = ri.reservation_id
  JOIN menu_item m      ON m.menu_id        = ri.menu_id
  JOIN menu_category c  ON c.category_id    = m.category_id
 WHERE r.status <> 'CANCELLED'
 GROUP BY m.item_name, c.category_name
 ORDER BY total_porsi DESC, nilai_penjualan DESC
 FETCH FIRST 5 ROWS ONLY;

PROMPT === BQ7: Meja yang belum pernah dipesan sama sekali (LEFT JOIN anti-join) ===
-- Harapan: meja id 4 (T04), 6 (T01 Dago), 13 (T03 BSD)
SELECT t.table_id, b.branch_name, t.table_no, t.capacity
  FROM dining_table t
  JOIN branch b ON b.branch_id = t.branch_id
  LEFT JOIN reservation r ON r.table_id = t.table_id
 WHERE r.reservation_id IS NULL
 ORDER BY t.table_id;

PROMPT === BQ8: Tingkat pembatalan + no-show per cabang dalam persen (agregasi kondisional) ===
-- Harapan: Kemang 2/14=14,3% | Dago 2/11=18,2% | BSD 1/9=11,1%
SELECT b.branch_name,
       COUNT(*) AS total,
       SUM(CASE WHEN r.status IN ('CANCELLED','NO_SHOW') THEN 1 ELSE 0 END) AS gagal,
       ROUND(100 * SUM(CASE WHEN r.status IN ('CANCELLED','NO_SHOW') THEN 1 ELSE 0 END) / COUNT(*), 1) AS persen_gagal
  FROM reservation r
  JOIN dining_table t ON t.table_id  = r.table_id
  JOIN branch b       ON b.branch_id = t.branch_id
 GROUP BY b.branch_name
 ORDER BY persen_gagal DESC;

PROMPT === BQ9: Pelanggan dengan total pembayaran di atas rata-rata pelanggan (subquery bersarang pada HAVING) ===
-- Harapan: rata-rata 600.777,78 -> Maya Kusuma 1.587.000, Putri Anggraini 1.051.000, Hendra Wijaya 680.000
SELECT c.full_name, SUM(p.amount) AS total_bayar
  FROM payment p
  JOIN reservation r ON r.reservation_id = p.reservation_id
  JOIN customer c    ON c.customer_id    = r.customer_id
 WHERE p.payment_status = 'PAID'
 GROUP BY c.full_name
HAVING SUM(p.amount) > (SELECT AVG(s.total)
                          FROM (SELECT SUM(p2.amount) AS total
                                  FROM payment p2
                                  JOIN reservation r2 ON r2.reservation_id = p2.reservation_id
                                 WHERE p2.payment_status = 'PAID'
                                 GROUP BY r2.customer_id) s)
 ORDER BY total_bayar DESC;
