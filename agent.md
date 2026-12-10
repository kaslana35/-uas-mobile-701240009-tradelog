# AGENT.md — Panduan Pengembangan Aplikasi TradeLog (Jurnal Trading)

Dokumen ini menjadi acuan bagi AI coding assistant dan pengembang selama membangun aplikasi **TradeLog** untuk **UAS Pemrograman Mobile (SIF65005) Kelas SI 5**.

---

## 1. Konteks & Ruang Lingkup Proyek
- **Nama Aplikasi:** TradeLog (Jurnal Trading)
- **Jenis Proyek:** Proyek Akhir Individu (Flutter Mobile App)
- **Batas Pengumpulan:** 21 Desember 2026
- **Pendekatan Fitur:**
  - Penyimpanan lokal permanen menggunakan **SQLite (`sqflite`)**.
  - **Tanpa** login/registrasi, **tanpa** kunci sidik jari/biometrik, dan **tanpa** halaman profil.
  - Fokus pada CRUD jurnal transaksi trading, validasi form, state management `Provider`, serta fitur pengayaan berupa pencarian, filter, grafik ringkasan, dan unit/widget test.

---

## 2. Tech Stack & Ketentuan Teknis Wajib
Setiap perubahan kode wajib mematuhi aturan berikut:
1. **Framework & Bahasa:** Flutter 3.x dan Dart 3.x (null safety aktif, gunakan **Material 3** / `useMaterial3: true`).
2. **Navigasi:** Minimal **4 halaman** yang saling terhubung dengan pengiriman data antarhalaman (misalnya mengirim objek `TradeEntry` ke halaman Detail dan Form Edit).
3. **Model Data:** Gunakan class model (`TradeEntry`) yang memiliki `fromMap()` dan `toMap()` untuk konversi SQLite.
4. **Form & Validasi:** Minimal 1 form input (Tambah/Edit Trade) dengan validasi ketat (field wajib tidak kosong, format angka valid untuk harga *entry*, *stop loss*, *take profit*, *lot*, dan *profit/loss*).
5. **CRUD Lengkap:** Create, Read, Update, dan Delete berjalan penuh. Aksi **Hapus** wajib menampilkan **dialog konfirmasi** (`AlertDialog`) sebelum data dihapus.
6. **Penyimpanan Permanen:** Gunakan **SQLite (`sqflite`)** agar data tetap tersimpan saat aplikasi ditutup.
7. **State Management:** Gunakan **`Provider`** untuk mengelola data yang dipakai di lebih dari satu halaman (misalnya `TradeProvider` untuk halaman Riwayat, Detail, dan Ringkasan Performa).
8. **Penanganan Keadaan (State Handling):** Setiap pengambilan/pengolahan data wajib menangani kondisi:
   - `loading` (menampilkan indikator muat)
   - `empty` (menampilkan tampilan informatif saat data kosong)
   - `error` (menampilkan pesan galat yang jelas)
9. **Branding Aplikasi:** Nama aplikasi dan ikon launcher wajib diganti dari bawaan Flutter (bukan `flutter_app` / ikon default Flutter).
10. **Kualitas Kode:** Wajib lolos `flutter analyze` **tanpa error**.

---

## 3. Struktur Folder Proyek
Jaga agar kode tetap modular, terbaca, dan tidak menumpuk di satu file. Gunakan struktur berikut di dalam `lib/`:

```text
lib/
├── main.dart                  # Entry point, konfigurasi Material 3 & MultiProvider
├── models/
│   └── trade_entry.dart       # Class model TradeEntry (fromMap, toMap, copyWith)
├── services/
│   └── database_helper.dart   # Koneksi SQLite & operasi query CRUD
├── providers/
│   └── trade_provider.dart    # ChangeNotifier (state loading/empty/error, filter, statistik)
├── screens/
│   ├── home_screen.dart       # Daftar riwayat trade + pencarian & filter
│   ├── trade_form_screen.dart # Form tambah & edit trade dengan validasi
│   ├── trade_detail_screen.dart # Rincian trade + tombol Edit & Hapus (konfirmasi)
│   └── summary_screen.dart    # Ringkasan performa (win rate, total PnL, grafik)
└── widgets/
    ├── trade_card.dart        # Komponen kartu item transaksi
    └── performance_chart.dart # Komponen grafik ringkasan Win vs Loss
```

---

## 4. Fitur Pengayaan (Nilai Tambah)
Implementasikan fitur pengayaan berikut agar memenuhi skor maksimal rubrik fungsionalitas:
- **Pencarian & Filter:** Cari berdasarkan nama pair/aset (misal `XAUUSD`, `BTCUSDT`) serta filter berdasarkan status (`Semua`, `Profit`, `Loss`) atau posisi (`Buy`, `Sell`).
- **Grafik Ringkasan:** Visualisasi perbandingan transaksi *Win* vs *Loss* atau ringkasan performa pada halaman statistik.
- **Automated Test:** Minimal 1 unit test (misal pengujian kalkulasi *win rate* dan total PnL di `TradeProvider`) atau widget test yang lolos `flutter test`.

---

## 5. Aturan Git, Commit, & Keamanan Repositori
- **Nama Repositori:** `-uas-mobile-701240009-tradelog` (sifat repositori: **Publik**).
- **Kebersihan Repo:** Gunakan `.gitignore` standar Flutter. Jangan unggah folder `build/` atau file rahasia/kredensial apa pun.
- **Pola Commit:**
  - Minimal **10 commit** yang tersebar di minimal **4 hari berbeda** (dilarang menumpuk semua perubahan dalam satu commit di hari terakhir).
  - Gunakan pesan commit yang deskriptif, contoh:
    - `init project dan konfigurasi struktur folder`
    - `tambah model TradeEntry dan DatabaseHelper SQLite`
    - `implementasi TradeProvider dengan state loading empty error`
    - `buat halaman form tambah trade dengan validasi`
- **Dokumentasi Sumber & AI:**
  - Catat setiap paket `pub.dev`, ikon, atau aset eksternal untuk dicantumkan di `README.md` dan Laporan PDF.
  - Catat bagian kode yang dibantu AI untuk dicantumkan di **Lampiran Laporan PDF**, dan pastikan seluruh kode dipahami untuk sesi **tanya jawab kode**.

---

## 6. Perintah Verifikasi Sebelum Commit / Build
Selalu jalankan perintah berikut sebelum melakukan commit penting atau build APK:
```bash
flutter analyze
flutter test
```
Untuk membuat APK release:
```bash
flutter build apk --release
```
Pastikan versi di `pubspec.yaml` sudah diatur (misal `version: 1.0.0+1`) sebelum build.
