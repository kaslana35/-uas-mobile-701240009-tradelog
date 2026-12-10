# PLAN.md — Rencana Pengembangan Aplikasi TradeLog (Jurnal Trading)

Rencana kerja proyek individu **UAS Pemrograman Mobile (SIF65005)** Kelas **SI 5** dengan batas pengumpulan **21 Desember 2026**.

---

## 1. Identitas & Konsep Aplikasi
- **Judul Aplikasi:** TradeLog
- **Masalah yang Diselesaikan:** Trader pemula sering mengulang kesalahan yang sama karena hanya melihat saldo akhir tanpa mencatat alasan *entry*, manajemen risiko (*stop loss* / *take profit*), serta evaluasi hasil *profit/loss* setiap transaksi.
- **4 Fitur Utama:**
  1. **Catat & Kelola Transaksi (CRUD):** Form input tervalidasi untuk pair/aset, posisi (*Buy/Sell*), harga *entry*, *stop loss*, *take profit*, lot, hasil *profit/loss*, tanggal, dan catatan evaluasi.
  2. **Riwayat & Detail Trade:** Daftar transaksi tersimpan permanen di SQLite beserta halaman detail dan konfirmasi hapus.
  3. **Filter & Pencarian Transaksi:** Cari pair/aset dan filter riwayat berdasarkan status (*Profit/Loss*) atau posisi (*Buy/Sell*).
  4. **Ringkasan Performa:** Menampilkan total transaksi, *win rate* (%), akumulasi *profit/loss*, dan grafik ringkasan.

---

## 2. Rancangan Data (SQLite & Class Model)
Nama tabel SQLite: `trades`

| Kolom | Tipe SQLite | Tipe Dart | Keterangan |
|---|---|---|---|
| `id` | `INTEGER PRIMARY KEY AUTOINCREMENT` | `int?` | ID unik transaksi |
| `pair` | `TEXT NOT NULL` | `String` | Nama aset/pair (misal `XAUUSD`, `BTCUSDT`) |
| `position` | `TEXT NOT NULL` | `String` | `Buy` atau `Sell` |
| `entry_price` | `REAL NOT NULL` | `double` | Harga masuk posisi |
| `stop_loss` | `REAL NOT NULL` | `double` | Batas rugi |
| `take_profit` | `REAL NOT NULL` | `double` | Target untung |
| `lot_size` | `REAL NOT NULL` | `double` | Ukuran lot/volume |
| `pnl` | `REAL NOT NULL` | `double` | Hasil profit (+) atau loss (-) |
| `trade_date` | `TEXT NOT NULL` | `String` | Tanggal transaksi (ISO-8601) |
| `notes` | `TEXT` | `String` | Catatan evaluasi / alasan entry |

---

## 3. Peta Navigasi & Daftar Layar (5 Layar Utama)
Susunan ini memenuhi syarat minimal 4 halaman terhubung sekaligus menyediakan minimal 5 layar utama untuk kebutuhan screenshot di `README.md`:

1. **Layar 1 — Beranda (`HomeScreen`):**
   - Menampilkan daftar kartu riwayat trade dari `TradeProvider`.
   - Memiliki kolom pencarian pair dan chip filter (`Semua`, `Profit`, `Loss`, `Buy`, `Sell`).
   - Menangani state `loading`, `empty`, dan `error`.
   - Tombol `+` (FAB) ke Layar 2, tap item ke Layar 3, dan navigasi ke Layar 5.
2. **Layar 2 — Form Tambah Trade (`TradeFormScreen`):**
   - Form input dengan validasi seluruh field numerik & teks wajib.
   - Simpan data baru ke SQLite melalui `TradeProvider`.
3. **Layar 3 — Detail Trade (`TradeDetailScreen`):**
   - Menerima objek `TradeEntry` dari Beranda.
   - Menampilkan rincian lengkap transaksi dan catatan evaluasi.
   - Tombol **Edit** (navigasi ke Layar 4 dengan membawa data `TradeEntry`) dan tombol **Hapus** (memunculkan `AlertDialog` konfirmasi).
4. **Layar 4 — Form Edit Trade (`TradeFormScreen` mode edit):**
   - Form terisi otomatis dengan data transaksi yang dipilih.
   - Memperbarui data di SQLite dan kembali ke tampilan terbaru.
5. **Layar 5 — Ringkasan Performa (`SummaryScreen`):**
   - Membaca data yang sama dari `TradeProvider`.
   - Menampilkan kartu ringkasan (Total Trade, Win Rate, Total Profit/Loss) dan grafik perbandingan *Win vs Loss*.

---

## 4. Rencana Tahapan Pengerjaan & Target Commit
Pengerjaan dibagi bertahap agar memenuhi minimal **10 commit** di minimal **4 hari berbeda**:

### Tahap 1: Pendaftaran Tema
- [ ] Daftarkan tema **TradeLog (Jurnal Trading)** ke dosen (Nama, NIM, Judul, Masalah, 4 Fitur Utama).
- [ ] Buat repositori GitHub publik: `-uas-mobile-701240009-tradelog`.

### Tahap 2: Rancangan (Hari 1)
- [ ] Buat proyek Flutter baru dengan Material 3 dan konfigurasi `.gitignore`.
- [ ] Simpan file `agent.md`, `plan.md`, wireframe layar, peta navigasi, dan rancangan tabel ke repositori.
- *Target commit:* minimal 2 commit (inisialisasi proyek & dokumen rancangan).

### Tahap 3: Implementasi Inti / Kemajuan 50% (Hari 2)
- [ ] Tambahkan dependensi `sqflite`, `path`, dan `provider` di `pubspec.yaml`.
- [ ] Buat `TradeEntry` (`fromMap`/`toMap`) dan `DatabaseHelper` (CRUD SQLite).
- [ ] Buat `TradeProvider` dengan state `loading`, `empty`, `error`.
- [ ] Bangun `HomeScreen`, `TradeFormScreen` (validasi), dan `TradeDetailScreen` (Edit & konfirmasi Hapus).
- *Target commit:* minimal 3 commit (model & DB, provider, layar CRUD).

### Tahap 4: Pengayaan & Poles Antarmuka (Hari 3)
- [ ] Implementasikan fitur pencarian pair dan filter (`Profit/Loss`, `Buy/Sell`).
- [ ] Bangun `SummaryScreen` (Total Trade, Win Rate, Total PnL, dan grafik ringkasan).
- [ ] Ganti nama aplikasi dan ikon launcher (bukan bawaan Flutter), atur `version: 1.0.0+1` di `pubspec.yaml`.
- [ ] Tambahkan minimal 1 unit test / widget test dan pastikan `flutter test` serta `flutter analyze` lolos tanpa error.
- *Target commit:* minimal 3 commit (pencarian/filter, halaman ringkasan & grafik, branding & test).

### Tahap 5: Pengujian & Build APK Release (Hari 4)
- [ ] Jalankan skenario *black-box testing* untuk seluruh fitur dan catat hasilnya.
- [ ] Jalankan `flutter build apk --release`.
- [ ] Ubah nama APK menjadi `TradeLog_701240009_v1.0.0.apk`.
- [ ] Uji pasang dan jalankan APK di minimal **1 HP Android sungguhan** (catat merek, tipe, dan versi Android).
- [ ] Unggah APK ke **GitHub Releases** dengan tag `v1.0.0`.
- *Target commit:* minimal 2 commit (perbaikan hasil uji & update dokumentasi).

### Tahap 6: Penyusunan Laporan, Video, & Pengumpulan Akhir (Sebelum 21 Desember 2026)
- [ ] Ambil minimal 5 screenshot layar utama dari aplikasi, simpan di folder `screenshots/`, dan lengkapi `README.md` (deskripsi, identitas, fitur, screenshot, teknologi, cara menjalankan, tautan APK & video).
- [ ] Susun **Laporan Proyek PDF** (12–20 halaman di luar lampiran, A4, Times New Roman 12 pt, spasi 1,5, margin 3-3-3-3 cm) dengan nama `Laporan_UAS_701240009_TradeLog.pdf` (Bab 1–6, Daftar Pustaka, Lampiran tautan & catatan pemakaian AI).
- [ ] Rekam **Video Penjelasan** (MP4, min. 720p, durasi 8–12 menit, wajah tampil sepanjang video tanpa masker/filter, suara sendiri tanpa AI, alur: pembukaan, konsep, demo APK, penjelasan kode, pengujian/kendala, penutup).
- [ ] Unggah video ke YouTube (Unlisted) atau Google Drive (akses siapa saja yang memiliki link) dengan judul: `UAS Pemrograman Mobile SI 5C – TradeLog – <Nama> 701240009`.
- [ ] Cek seluruh tautan lewat jendela **incognito** sebelum submit ke formulir pengumpulan.
- [ ] Siapkan pemahaman kode untuk sesi **tanya jawab kode**.
