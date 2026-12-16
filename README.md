# MejaKita - Sistem Basis Data Reservasi Restoran

Proyek UAS **INF209 Basis Data** (Genap 2025/2026) pada Oracle Database. Basis data ini mencegah double booking, menjaga kapasitas dan alur status reservasi, serta mencatat pre-order menu dan pembayaran deposit untuk restoran fiktif **MejaKita** (3 cabang). Seluruh data bersifat sintetis.

Dosen: Riny Nurhajati, S.T., M.T.I. | Program Studi Informatika

## Anggota

| Anggota | NIM | Kontribusi |
|---|---|---|
| Muhammad Ahdanierrofie Ikhsan | 2025071008 | Analisis kebutuhan, ERD dan normalisasi, DDL, seed, query BQ1-BQ9, VIEW |
| Muhammad Lutfi Hidayat | 2025071009 | Transaksi, optimasi, PL/SQL, keamanan, pengujian |

## Struktur Folder

```
Project_UAS_BasisData/
├── README.md
├── sql/
│   ├── 00_drop.sql                      # Hapus objek lama (reset skema)
│   ├── 01_ddl.sql                       # 10 tabel, constraint, index
│   ├── 02_seed.sql                      # Data uji sintetis (34 reservasi)
│   ├── 03_dml.sql                       # INSERT, UPDATE, DELETE + ROLLBACK
│   ├── 04_queries.sql                   # Query bisnis BQ1-BQ9
│   ├── 05_transaction_view.sql          # COMMIT/ROLLBACK/SAVEPOINT dan 4 VIEW
│   ├── 06_optimization.sql              # EXPLAIN PLAN, index, optimasi query
│   ├── 07_plsql.sql                     # Trigger, prosedur, fungsi, cursor
│   ├── 08_security.sql                  # Role dan hak akses (least privilege)
│   ├── 08b_security_user_opsional.sql   # Pembuatan user uji (opsional)
│   ├── 09_tests.sql                     # Pengujian: 65 test case
│   ├── run_all.sql                      # Menjalankan semua skrip berurutan
│   └── tools_gen_seed.py                # Generator seed (opsional, Python 3)
├── docs/
│   ├── D01_Analisis_Kebutuhan.pdf
│   ├── D02_Paket_Desain.pdf
│   ├── D08_Test_Plan_dan_Evidence.pdf
│   ├── D09_Laporan_Teknis.pdf
│   ├── D10_Slide_Presentasi.pptx
│   └── D10_pembagian_peran_dan_skenario_demo.md
├── diagrams/
│   ├── erd_konseptual.png / .dot
│   └── erd_logikal.png / .dot
├── evidence/                            # Screenshot eksekusi dan hasil_run_all.log
└── publikasi/
    ├── D11_artikel_medium.md
    ├── D11_posting_linkedin_ahdan.md
    ├── D11_posting_linkedin_lutfi.md
    └── D11_bukti_publikasi_checklist.md
```

## Pemetaan Deliverable

| Kode | Isi | Lokasi |
|---|---|---|
| D01 | Analisis kebutuhan | `docs/D01_Analisis_Kebutuhan.pdf` |
| D02 | Desain, ERD, normalisasi | `docs/D02_Paket_Desain.pdf`, `diagrams/` |
| D03 | Skema (DDL) | `sql/01_ddl.sql` |
| D04 | Seed dan DML | `sql/02_seed.sql`, `sql/03_dml.sql` |
| D05 | Query bisnis | `sql/04_queries.sql` |
| D06 | Transaksi dan VIEW | `sql/05_transaction_view.sql` |
| D07 | Optimasi, PL/SQL, keamanan | `sql/06_optimization.sql`, `07_plsql.sql`, `08_security.sql` |
| D08 | Test plan dan evidence | `docs/D08_Test_Plan_dan_Evidence.pdf`, `sql/09_tests.sql`, `evidence/` |
| D09 | Laporan teknis | `docs/D09_Laporan_Teknis.pdf` |
| D10 | Slide, pembagian peran, skenario demo | `docs/D10_*` |
| D11 | Publikasi | `publikasi/` |

## Skema Singkat

10 tabel: `customer`, `branch`, `dining_table`, `time_slot`, `menu_category`, `menu_item`, `reservation`, `reservation_item`, `payment`, `audit_log`.

Aturan kunci: unique index fungsional `ux_res_active_slot` menolak double booking pada reservasi aktif, tetapi tetap mengizinkan pemesanan ulang setelah reservasi dibatalkan.

## Versi dan Dependensi

- Oracle Database 26ai (kompatibel 23ai; memakai `DROP ... IF EXISTS` dan kolom IDENTITY).
- Klien: Oracle SQL Developer, SQLcl/SQL*Plus, atau Oracle FreeSQL.
- Hak minimum: `CREATE SESSION`, `CREATE TABLE`, `CREATE VIEW`, `CREATE PROCEDURE`, `CREATE TRIGGER`, dan quota tablespace. `CREATE ROLE`/`CREATE USER` bersifat opsional.
- Tanpa dependensi lain (generator seed opsional memerlukan Python 3).

## Cara Menjalankan (dari Skema Kosong)

1. Masuk ke skema kosong milik sendiri (bukan SYS/SYSTEM).
2. **SQL*Plus/SQLcl:** `cd sql`, lalu `@run_all.sql` (log tersimpan di `../evidence/hasil_run_all.log`).
   **SQL Developer:** Run Script (F5) untuk `00` sampai `09` secara berurutan.
   **FreeSQL:** jalankan tiap berkas secara berurutan.
3. Pembuatan user uji (opsional) ada di `08b_security_user_opsional.sql`; password diminta saat dijalankan dan tidak disimpan di berkas.
4. Hasil pengujian: `SELECT * FROM test_result ORDER BY tc_id;`
5. Untuk mengulang dengan kondisi awal identik, jalankan ulang mulai dari `00_drop.sql`.

## Mengambil Proyek dan Persiapan Demo

```
git clone https://github.com/muhammadahdan/Project_UAS_BasisData.git
cd Project_UAS_BasisData/sql
```

`git clone` hanya mengambil berkas skrip dan dokumen; database Oracle harus dibangun ulang dengan menjalankan skrip pada skema kosong (lihat "Cara Menjalankan" di atas).

- Bila demo dilakukan di komputer yang sudah memiliki skemanya, clone tidak diperlukan.
- Bila demo di komputer lain, clone (atau unduh ZIP lewat **Code > Download ZIP**), lalu jalankan `00` sampai `09` pada skema kosong. Langkah `CREATE ROLE` di

## Ringkasan Hasil Pengujian

Eksekusi di Oracle (skema `RESTAURANT_RESERVATION`): **65 test case, 61 PASS, 1 FAIL, 3 SKIPPED**. Rincian ada di `docs/D08_Test_Plan_dan_Evidence.pdf`.

- **FAIL (TC-V06):** INSERT ke VIEW agregat ditolak dengan `ORA-01779`, bukan `ORA-42399` seperti ekspektasi awal. Database menolak DML-nya; ekspektasi pada skrip telah dikoreksi.
- **SKIPPED (TC-S01 s.d. S03):** akun skema tidak memiliki hak `CREATE ROLE` (`ORA-01031`).

## Catatan

- Seluruh data sintetis; tidak ada data pribadi nyata.
- Evidence tidak memuat password atau connection string.
