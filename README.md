# MejaKita - Basis Data Reservasi Restoran (UAS INF209 Basis Data, Genap 2025/2026)
Dosen: Riny Nurhajati, S.T., M.T.I. | Program Studi Informatika

## Anggota dan kontribusi
| Anggota | NIM | Kontribusi (sesuaikan) |
|---|---|---|
| Muhammad Ahdanierrofie Ikhsan | 2025071008 | Analisis, ERD/normalisasi, DDL, seed, query BQ1-BQ9, VIEW |
| Muhammad Lutfi Hidayat | 2025071009 | Transaksi, optimasi, PL/SQL, keamanan, harness uji |

## Isi paket (pemetaan D01-D12)
| Kode | Berkas |
|---|---|
| D01 | docs/D01_Analisis_Kebutuhan.pdf |
| D02 | docs/D02_Paket_Desain.pdf, diagrams/ (ERD .png + sumber .dot) |
| D03 | sql/01_ddl.sql |
| D04 | sql/02_seed.sql, sql/03_dml.sql (generator: sql/tools_gen_seed.py) |
| D05 | sql/04_queries.sql |
| D06 | sql/05_transaction_view.sql |
| D07 | sql/06_optimization.sql, 07_plsql.sql, 08_security.sql |
| D08 | docs/D08_Test_Plan_dan_Evidence.pdf, sql/09_tests.sql, evidence/ |
| D09 | docs/D09_Laporan_Teknis.pdf |
| D10 | docs/D10_Slide_Presentasi.pptx, docs/D10_pembagian_peran_dan_skenario_demo.md |
| D11 | publikasi/ (artikel, 2 posting LinkedIn, checklist bukti) |

## Versi dan dependensi
Oracle Database 26ai (kompatibel 23ai; memakai `DROP ... IF EXISTS` dan kolom IDENTITY). Klien: Oracle SQL Developer, SQLcl/SQL*Plus, atau Oracle FreeSQL. Hak minimum: CREATE SESSION/TABLE/VIEW/PROCEDURE/TRIGGER + quota; CREATE ROLE/USER opsional. Tanpa dependensi lain (generator seed opsional: Python 3).

## Cara menjalankan ulang (dari skema kosong)
1. Masuk ke skema kosong milik sendiri (bukan SYS).
2. SQL*Plus/SQLcl: `cd sql` lalu `@run_all.sql` (log ke ../evidence/hasil_run_all.log). SQL Developer: Run Script (F5) untuk 00 sampai 09 berurutan. FreeSQL: jalankan tiap berkas berurutan.
3. Pada 08_security.sql, password pengguna uji diminta lewat prompt (boleh dikosongkan). Tidak ada password di berkas.
4. Hasil uji: `SELECT * FROM test_result ORDER BY tc_id;` - harap tidak ada FAIL. Test keamanan dapat berstatus SKIPPED bila akun tidak berhak CREATE ROLE.
5. Reproduksi: jalankan ulang mulai 00_drop.sql agar kondisi awal identik.

## Catatan jujur
- Seluruh data sintetis; tidak ada data pribadi nyata.
