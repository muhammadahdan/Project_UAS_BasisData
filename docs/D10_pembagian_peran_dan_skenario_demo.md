# D10 - Pembagian Peran dan Daftar Skenario Demo
## Peran (usulan, sesuaikan dengan kontribusi sebenarnya - viva bersifat individual)
- Muhammad Ahdanierrofie Ikhsan (2025071008): D01, D02, DDL, seed, query BQ1-BQ9, VIEW.
- Muhammad Lutfi Hidayat (2025071009): transaksi, optimasi EXPLAIN PLAN, PL/SQL, keamanan, harness uji (09_tests.sql).
- Bersama: laporan D09, slide D10, artikel dan README. Keduanya wajib memahami seluruh skema dan skrip.
## Skenario demo (urut)
1. Deploy dari skema kosong (run_all.sql atau 00-02) -> 10 tabel, 34 reservasi.
2. Query bisnis BQ1, BQ4, BQ9 (04_queries.sql).
3. Uji constraint negatif: TC-C03 (ORA-02290), TC-R02 (ORA-02292).
4. Negatif utama: double booking (TC-R06 / sp_make_reservation -> ORA-20010).
5. Transaksi: SAVEPOINT + ROLLBACK dengan bukti sebelum-sesudah (05 bagian A).
6. Perubahan data lewat VIEW: UPDATE v_active_reservation OK, lalu ORA-01402; READ ONLY -> ORA-42399.
7. Trigger: tamu melebihi kapasitas (ORA-20001).
8. 09_tests.sql: tampilkan ringkasan PASS/FAIL.
9. Siap modifikasi query langsung (ubah HAVING BQ3, tambah kolom BQ1).
