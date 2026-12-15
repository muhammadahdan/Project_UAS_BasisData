-- =====================================================================
-- 06_optimization.sql (D07 bagian optimasi) - EXPLAIN PLAN sebelum/sesudah
-- Data seed hanya 34 baris, terlalu kecil untuk memperlihatkan perbedaan plan.
-- Karena itu dibuat tabel beban RES_PERF (100.000 baris sintetis, di-DROP
-- oleh 00_drop.sql) lalu dibandingkan: FULL TABLE SCAN vs INDEX RANGE SCAN.
-- Angka COST dan nama operasi pada plan DIISI OLEH ORACLE saat dijalankan;
-- salin hasilnya ke D09 Bab Hasil Optimasi.
-- =====================================================================
SET DEFINE OFF
SET LINESIZE 200
SET PAGESIZE 100

PROMPT === Menyiapkan tabel beban RES_PERF (100.000 baris) ===
CREATE TABLE res_perf AS
SELECT LEVEL                                       AS perf_id,
       MOD(LEVEL, 500) + 1                         AS customer_id,
       MOD(LEVEL, 15)  + 1                         AS table_id,
       DATE '2026-01-01' + MOD(LEVEL, 365)         AS reservation_date,
       MOD(LEVEL, 5)   + 1                         AS slot_id,
       CASE MOD(LEVEL, 10) WHEN 0 THEN 'CANCELLED' WHEN 1 THEN 'NO_SHOW' ELSE 'COMPLETED' END AS status
  FROM dual CONNECT BY LEVEL <= 100000;

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'RES_PERF');
END;
/

PROMPT ================= KASUS 1: filter tanggal tanpa index =================
EXPLAIN PLAN SET STATEMENT_ID = 'K1_SEBELUM' FOR
SELECT perf_id, customer_id, status FROM res_perf WHERE reservation_date = DATE '2026-06-15';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'K1_SEBELUM', 'TYPICAL'));

CREATE INDEX ix_perf_date ON res_perf (reservation_date);
BEGIN DBMS_STATS.GATHER_TABLE_STATS(USER, 'RES_PERF', cascade => TRUE); END;
/

PROMPT ================= KASUS 1: SESUDAH index =================
EXPLAIN PLAN SET STATEMENT_ID = 'K1_SESUDAH' FOR
SELECT perf_id, customer_id, status FROM res_perf WHERE reservation_date = DATE '2026-06-15';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'K1_SESUDAH', 'TYPICAL'));

PROMPT ================= KASUS 2: predikat non-sargable TRUNC() menghalangi index =================
EXPLAIN PLAN SET STATEMENT_ID = 'K2_SEBELUM' FOR
SELECT COUNT(*) FROM res_perf WHERE TRUNC(reservation_date, 'MM') = DATE '2026-06-01';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'K2_SEBELUM', 'TYPICAL'));

PROMPT ================= KASUS 2: ditulis ulang sebagai rentang (sargable) =================
EXPLAIN PLAN SET STATEMENT_ID = 'K2_SESUDAH' FOR
SELECT COUNT(*) FROM res_perf
 WHERE reservation_date >= DATE '2026-06-01' AND reservation_date < DATE '2026-07-01';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'K2_SESUDAH', 'TYPICAL'));

PROMPT ================= KASUS 3: composite index (customer_id, status) untuk riwayat pelanggan =================
EXPLAIN PLAN SET STATEMENT_ID = 'K3_SEBELUM' FOR
SELECT perf_id, reservation_date FROM res_perf WHERE customer_id = 77 AND status = 'COMPLETED';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'K3_SEBELUM', 'TYPICAL'));

CREATE INDEX ix_perf_cust_status ON res_perf (customer_id, status);
BEGIN DBMS_STATS.GATHER_TABLE_STATS(USER, 'RES_PERF', cascade => TRUE); END;
/
EXPLAIN PLAN SET STATEMENT_ID = 'K3_SESUDAH' FOR
SELECT perf_id, reservation_date FROM res_perf WHERE customer_id = 77 AND status = 'COMPLETED';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'K3_SESUDAH', 'TYPICAL'));

PROMPT ================= RINGKASAN COST (baris id=0 pada PLAN_TABLE) =================
SELECT statement_id, operation, cost
  FROM plan_table
 WHERE id = 0 AND statement_id LIKE 'K%'
 ORDER BY statement_id;

PROMPT === Design review: index yang ada pada skema inti ===
SELECT index_name, table_name, uniqueness
  FROM user_indexes
 WHERE table_name IN ('RESERVATION','RESERVATION_ITEM','PAYMENT','DINING_TABLE','MENU_ITEM')
 ORDER BY table_name, index_name;
