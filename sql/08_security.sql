-- =====================================================================
-- 08_security.sql (D07 bagian keamanan) - Role, hak akses minimum, uji privilege
-- Pembuatan ROLE/USER membutuhkan hak CREATE ROLE / CREATE USER. Pada akun
-- terbatas (mis. Oracle FreeSQL) langkah itu otomatis DILEWATI dengan pesan,
-- dan uji privilege dicatat sebagai SKIPPED, bukan dipalsukan.
-- TIDAK ADA password di berkas ini. Pembuatan user uji (opsional, butuh hak CREATE USER) ada di 08b_security_user_opsional.sql.
-- =====================================================================
SET DEFINE OFF
SET SERVEROUTPUT ON
SET LINESIZE 200

PROMPT === 1. Membuat ROLE berbasis tugas (prinsip least privilege) ===
DECLARE
  PROCEDURE jalankan(p_sql VARCHAR2) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    DBMS_OUTPUT.PUT_LINE('OK      : ' || p_sql);
  EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('DILEWATI: ' || p_sql || '  -> ' || SQLERRM);
  END;
BEGIN
  jalankan('DROP ROLE IF EXISTS role_resto_admin');
  jalankan('DROP ROLE IF EXISTS role_resto_kasir');
  jalankan('DROP ROLE IF EXISTS role_resto_viewer');
  jalankan('CREATE ROLE role_resto_admin');
  jalankan('CREATE ROLE role_resto_kasir');
  jalankan('CREATE ROLE role_resto_viewer');
END;
/

PROMPT === 2. GRANT objek: admin penuh, kasir terbatas, viewer hanya VIEW ===
DECLARE
  v_owner VARCHAR2(60) := SYS_CONTEXT('USERENV','CURRENT_SCHEMA');
  PROCEDURE jalankan(p_sql VARCHAR2) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    DBMS_OUTPUT.PUT_LINE('OK      : ' || p_sql);
  EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('DILEWATI: ' || p_sql || '  -> ' || SQLERRM);
  END;
BEGIN
  -- admin
  FOR t IN (SELECT table_name FROM user_tables
             WHERE table_name IN ('CUSTOMER','BRANCH','DINING_TABLE','TIME_SLOT','MENU_CATEGORY',
                                  'MENU_ITEM','RESERVATION','RESERVATION_ITEM','PAYMENT')) LOOP
    jalankan('GRANT SELECT, INSERT, UPDATE, DELETE ON ' || v_owner || '.' || t.table_name || ' TO role_resto_admin');
  END LOOP;
  -- kasir: boleh membaca master, membuat/mengubah reservasi dan pembayaran, TIDAK boleh DELETE
  jalankan('GRANT SELECT ON ' || v_owner || '.customer         TO role_resto_kasir');
  jalankan('GRANT SELECT ON ' || v_owner || '.dining_table     TO role_resto_kasir');
  jalankan('GRANT SELECT ON ' || v_owner || '.menu_item        TO role_resto_kasir');
  jalankan('GRANT SELECT, INSERT, UPDATE ON ' || v_owner || '.reservation      TO role_resto_kasir');
  jalankan('GRANT SELECT, INSERT, UPDATE ON ' || v_owner || '.reservation_item TO role_resto_kasir');
  jalankan('GRANT SELECT, INSERT         ON ' || v_owner || '.payment           TO role_resto_kasir');
  jalankan('GRANT EXECUTE ON ' || v_owner || '.sp_make_reservation   TO role_resto_kasir');
  jalankan('GRANT EXECUTE ON ' || v_owner || '.sp_cancel_reservation TO role_resto_kasir');
  -- viewer: hanya VIEW (kontak pelanggan tidak terlihat karena v_customer_basic tanpa email/telepon)
  jalankan('GRANT SELECT ON ' || v_owner || '.v_reservation_detail TO role_resto_viewer');
  jalankan('GRANT SELECT ON ' || v_owner || '.v_branch_revenue     TO role_resto_viewer');
  jalankan('GRANT SELECT ON ' || v_owner || '.v_customer_basic     TO role_resto_viewer');
END;
/

PROMPT === 2b. Hak sistem yang dimiliki akun ini (bukti bila CREATE ROLE tidak tersedia) ===
SELECT privilege FROM session_privs ORDER BY privilege;

PROMPT === 3. Bukti hak akses yang terpasang ===
SELECT role, table_name, privilege
  FROM role_tab_privs
 WHERE role LIKE 'ROLE_RESTO%'
 ORDER BY role, table_name, privilege;