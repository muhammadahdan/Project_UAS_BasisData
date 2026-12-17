# Mencegah Double Booking di Level Database: Merancang Sistem Reservasi Restoran dengan Oracle

*Proyek UAS INF209 Basis Data — Program Studi Informatika*
**Tim:** Muhammad Ahdanierrofie Ikhsan (2025071008) dan Muhammad Lutfi Hidayat (2025071009)
**Repositori:** https://github.com/muhammadahdan/Project_UAS_BasisData

## Masalah
Restoran keluarga fiktif **MejaKita** (3 cabang) mencatat reservasi lewat buku dan chat. Akibatnya dua kelompok dijanjikan meja yang sama, rombongan ditempatkan di meja yang terlalu kecil, deposit tidak terhubung ke reservasi, dan manajemen tidak punya data jam ramai atau tingkat no-show. Kami merancang basis data Oracle yang membuat kesalahan-kesalahan itu *tidak mungkin terjadi*. Seluruh data bersifat sintetis.

## Konteks pengguna
Kasir/resepsionis (membuat dan membatalkan reservasi), manajer cabang (laporan), administrator basis data (hak akses), dan pelanggan. Kami merumuskan 13 aturan bisnis dan 9 pertanyaan bisnis, lalu memetakannya pada entitas dan query lewat matriks keterlacakan.

## Desain dan ERD
![ERD logikal](erd_logikal.png)
Sembilan tabel bisnis plus satu tabel audit: `customer`, `branch`, `dining_table`, `time_slot`, `menu_category`, `menu_item`, `reservation`, `reservation_item`, `payment`, `audit_log`. Relasi many-to-many reservasi–menu diuraikan menjadi tabel asosiatif `reservation_item` dengan PK komposit.

**Normalisasi singkat.** Lembar reservasi manual memuat kelompok menu berulang (melanggar 1NF), atribut menu yang hanya bergantung pada sebagian kunci (2NF), dan atribut pelanggan/meja/cabang yang bergantung transitif (3NF). Setelah dipecah, setiap atribut non-kunci bergantung pada kunci, seluruh kunci, dan tidak lain selain kunci. Pengecualian yang disengaja: `unit_price` menyimpan harga saat pemesanan agar nilai transaksi lama tidak berubah ketika harga menu naik.

## Skema: aturan bisnis sebagai constraint
Kesalahan paling mahal adalah double booking. UNIQUE biasa pada (meja, slot, tanggal) tampak cukup, tetapi memblokir pemesanan ulang meja setelah reservasi dibatalkan. Solusi kami adalah *unique index fungsional* yang hanya mengindeks reservasi aktif:

```sql
CREATE UNIQUE INDEX ux_res_active_slot ON reservation (
  CASE WHEN status NOT IN ('CANCELLED','NO_SHOW') THEN table_id END,
  CASE WHEN status NOT IN ('CANCELLED','NO_SHOW') THEN slot_id END,
  CASE WHEN status NOT IN ('CANCELLED','NO_SHOW') THEN reservation_date END);
```
Ekspresi `CASE` menghasilkan `NULL` untuk reservasi batal/no-show sehingga barisnya tidak ikut diindeks. Aturan ditegakkan atomik oleh Oracle, tanpa risiko race condition yang muncul bila kita memeriksa dengan `SELECT COUNT` di dalam trigger. Saat diuji, percobaan memesan meja dan slot yang sama dua kali ditolak dengan `ORA-00001`.

## Contoh SQL dan JOIN
Pertanyaan: *berapa reservasi tiap cabang, dan berapa yang selesai?*
```sql
SELECT b.branch_name,
       COUNT(*) AS total_reservasi,
       SUM(CASE WHEN r.status = 'COMPLETED' THEN 1 ELSE 0 END) AS selesai
  FROM reservation r
  JOIN dining_table t ON t.table_id  = r.table_id
  JOIN branch b       ON b.branch_id = t.branch_id
 GROUP BY b.branch_name
 ORDER BY total_reservasi DESC;
```
Tiga `JOIN` menelusuri reservasi → meja → cabang. Hasilnya di Oracle sama dengan hitungan independen kami dari seed: Kemang 14 (6 selesai), Dago 11 (4), BSD 9 (3).

<img width="1476" height="903" alt="d05_BQ01" src="https://github.com/user-attachments/assets/c92923ca-bf20-4dc9-b75d-a7a7822f7324" />


Query kedua, slot waktu paling diminati (tanpa reservasi batal/no-show), menempatkan Makan Malam 2 di puncak dengan 16 reservasi:

<img width="1127" height="497" alt="d05_BQ02" src="https://github.com/user-attachments/assets/0868f9f2-f518-48d5-a66c-d6e3fd9f51ce" />

 Query lain memakai `HAVING` (pelanggan setia), `NOT EXISTS` (meja kosong), anti-join (meja tak pernah dipesan), dan subquery di `HAVING` (pelanggan di atas rata-rata).

## VIEW
Empat VIEW: *simple* (`v_customer_basic`, menyembunyikan email/telepon), *simple + WITH CHECK OPTION* (`v_active_reservation`), *join* dan *aggregate* dengan `WITH READ ONLY`. Mengubah status ke `CONFIRMED` lewat `v_active_reservation` berhasil, tetapi mengubahnya ke `COMPLETED` ditolak `ORA-01402` karena baris keluar dari filter VIEW. `UPDATE` pada VIEW join read-only ditolak `ORA-42399`, sedangkan `INSERT` ke VIEW agregat ditolak `ORA-01779`.

## Transaksi
```sql
INSERT INTO reservation (...) VALUES (...);   -- pertama
SAVEPOINT sp_setelah_pertama;
INSERT INTO reservation (...) VALUES (...);   -- kedua
ROLLBACK TO SAVEPOINT sp_setelah_pertama;     -- hanya yang kedua batal
COMMIT;
```
Kami juga menguji atomisitas pembayaran: perubahan status dan `INSERT` deposit dibatalkan bersama, dan reservasi kembali ke status `PENDING`.

## PL/SQL dan keamanan
Empat trigger (kapasitas, tanggal, alur status, snapshot harga + audit), prosedur dengan *exception handling* (`DUP_VAL_ON_INDEX` menjadi `ORA-20010`, pelanggaran FK menjadi `ORA-20011`), cursor eksplisit berparameter, dan cursor `FOR UPDATE ... WHERE CURRENT OF`. Seluruh 10 objek PL/SQL berstatus `VALID` setelah kompilasi, dan `USER_ERRORS` kosong. Hak akses dirancang dengan tiga role berprinsip least privilege; kasir tidak punya `DELETE`.

## Pengujian
Kami menyiapkan 65 test case positif dan negatif yang dijalankan lewat skrip PL/SQL. Setiap kasus mencatat *expected*, *actual* (dibaca langsung dari Oracle), dan status ke tabel `TEST_RESULT`; uji negatif memeriksa `SQLCODE` spesifik, bukan sekadar "ada error". Tanggal uji relatif terhadap `SYSDATE` sehingga hasilnya bisa direproduksi kapan pun.

Hasil eksekusi pertama di Oracle: **61 lulus, 1 gagal, 3 dilewati**.

| Kategori | Jumlah | Lulus | Gagal | Dilewati |
|---|---|---|---|---|
| Constraint | 9 | 9 | 0 | 0 |
| Relasi | 8 | 8 | 0 | 0 |
| DML/DQL | 10 | 10 | 0 | 0 |
| Transaksi | 3 | 3 | 0 | 0 |
| Pemulihan | 1 | 1 | 0 | 0 |
| VIEW | 8 | 7 | 1 | 0 |
| Trigger | 7 | 7 | 0 | 0 |
| PL/SQL | 9 | 9 | 0 | 0 |
| Keamanan | 3 | 0 | 0 | 3 |
| Deployment | 7 | 7 | 0 | 0 |
| **Total** | **65** | **61** | **1** | **3** |

Seed tetap kanonik setelah seluruh uji dijalankan (34 reservasi), karena perubahan data dibatalkan dengan `ROLLBACK`.

## Temuan dan kendala
- **Satu kegagalan karena salah ekspektasi.** Kami mengira `INSERT` ke VIEW agregat ditolak dengan `ORA-42399`, padahal Oracle 26ai mengembalikan `ORA-01779`. Database tetap menolak DML-nya, jadi yang salah adalah ekspektasi kami. Kami mencatatnya sebagai FAIL apa adanya, lalu mengoreksi skripnya.
- **Aturan kenaikan tier tidak menghasilkan data.** Aturan awal (≥3 reservasi `COMPLETED`) mengubah 0 baris pada seed. Aturan diubah menjadi ≥3 reservasi tidak batal, dan 2 pelanggan naik ke SILVER.
- **Statistik tabel besar terlalu lama.** `DBMS_STATS.GATHER_TABLE_STATS` pada 100.000 baris terhenti dengan `ORA-01013`. Panggilannya kami hapus karena `CREATE TABLE AS SELECT` dan `CREATE INDEX` sudah mengumpulkan statistik otomatis.
- **Uji keamanan dilewati.** Akun skema tidak punya hak `CREATE ROLE` (`ORA-01031`), sehingga tiga test case keamanan dicatat *SKIPPED*, tidak dipalsukan. Pembatasan data sensitif tetap terbukti lewat VIEW tanpa kolom email dan telepon.
- UNIQUE biasa memblokir pemesanan ulang setelah pembatalan, sehingga kami beralih ke unique index fungsional.
- Slot terakhir (sampai 23:00) melampaui jam tutup dua cabang (22:00), sehingga jam cabang diseragamkan. Validasi jam-vs-slot dicatat sebagai batasan.
- Seed 34 baris terlalu kecil untuk menunjukkan beda execution plan, sehingga kami memakai tabel beban 100.000 baris.

## Kesimpulan
Memindahkan aturan bisnis ke database membuat kesalahan seperti double booking ditolak apa pun aplikasinya. Pengujian juga mengajarkan bahwa hasil gagal dan dilewati yang dicatat jujur lebih berguna daripada tabel yang hijau semua. Pekerjaan lanjutan: validasi jam operasional, penggabungan meja, dan integrasi payment gateway.

## Referensi
- Oracle. *Oracle Database SQL Language Reference* dan *PL/SQL Language Reference*, docs.oracle.com.
- Elmasri & Navathe. *Fundamentals of Database Systems*. Pearson.
- Coronel & Morris. *Database Systems: Design, Implementation, and Management*. Cengage.
- Mata kuliah INF209 Basis Data, Dosen: Riny Nurhajati, S.T., M.T.I.
