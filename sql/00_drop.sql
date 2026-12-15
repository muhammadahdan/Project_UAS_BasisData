-- =====================================================================
-- 00_drop.sql - Membersihkan skema agar deployment bisa diulang dari nol
-- Aman dijalankan pada skema kosong (IF EXISTS, Oracle 23ai/26ai).
-- =====================================================================
SET DEFINE OFF
PROMPT === Membersihkan objek lama (jika ada) ===

DROP VIEW IF EXISTS v_reservation_detail;
DROP VIEW IF EXISTS v_active_reservation;
DROP VIEW IF EXISTS v_branch_revenue;
DROP VIEW IF EXISTS v_customer_basic;

DROP PROCEDURE IF EXISTS sp_make_reservation;
DROP PROCEDURE IF EXISTS sp_cancel_reservation;
DROP PROCEDURE IF EXISTS sp_daily_report;
DROP PROCEDURE IF EXISTS sp_mark_no_show;
DROP PROCEDURE IF EXISTS sp_test_log;
DROP FUNCTION  IF EXISTS fn_preorder_total;
DROP FUNCTION  IF EXISTS fn_table_available;

DROP TABLE IF EXISTS test_result      CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS res_perf         CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS audit_log        CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS payment          CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS reservation_item CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS reservation      CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS menu_item        CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS menu_category    CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS time_slot        CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS dining_table     CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS branch           CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS customer         CASCADE CONSTRAINTS PURGE;

PROMPT === Selesai: skema bersih ===
