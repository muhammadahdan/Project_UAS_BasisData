-- =====================================================================
-- run_all.sql - Deployment penuh dari skema kosong (SQL*Plus / SQLcl / SQL Developer "Run Script")
-- Jalankan dari folder sql/ :   @run_all.sql
-- Untuk Oracle FreeSQL (web): buka dan jalankan tiap berkas 00..09 secara berurutan.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON SIZE UNLIMITED
SPOOL ../evidence/hasil_run_all.log
@00_drop.sql
@01_ddl.sql
@02_seed.sql
@03_dml.sql
@04_queries.sql
@05_transaction_view.sql
@06_optimization.sql
@07_plsql.sql
@08_security.sql
SPOOL OFF
