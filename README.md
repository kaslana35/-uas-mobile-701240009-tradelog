# TradeLog — Jurnal Trading

Aplikasi mobile Flutter untuk mencatat, mengevaluasi, dan merangkum transaksi trading secara permanen di perangkat.

## Identitas

| Keterangan | Isi |
|---|---|
| Nama aplikasi | TradeLog |
| Nama mahasiswa | `<Nama>` |
| NIM | 701240009 |
| Mata kuliah | Pemrograman Mobile (SIF65005) |
| Kelas | SI 5 |
| Jenis proyek | Proyek Akhir Individu |
| Batas pengumpulan | 21 Desember 2026 |

## Latar belakang

Trader pemula sering mengulang kesalahan yang sama karena hanya melihat saldo akhir tanpa mencatat alasan *entry*, manajemen risiko (*stop loss* / *take profit*), dan evaluasi hasil *profit/loss* tiap transaksi. TradeLog menyediakan jurnal transaksi lokal yang tervalidasi dan ringkasan performa untuk membantu evaluasi tersebut.

## Fitur utama

1. **Catat & kelola transaksi (CRUD)** — form tervalidasi untuk pair/aset, posisi (Buy/Sell), harga entry, stop loss, take profit, lot, profit/loss, tanggal, dan catatan evaluasi. Hapus dengan dialog konfirmasi.
2. **Riwayat & detail trade** — data tersimpan permanen di SQLite, dengan halaman detail dan state `loading` / `empty` / `error`.
3. **Filter & pencarian** — cari pair/aset (mis. `XAUUSD`, `BTCUSDT`) dan filter status (Semua/Profit/Loss) serta posisi (Semua/Buy/Sell).
4. **Ringkasan performa** — total transaksi, *win rate*, akumulasi profit/loss, dan grafik perbandingan Win vs Loss.

## Tampilan

| Layar | Deskripsi | Screenshot |
|---|---|---|
| Beranda | Daftar riwayat, pencarian, filter, FAB tambah | `screenshots/01-home.png` |
| Form Tambah | Input transaksi dengan validasi | `screenshots/02-form-add.png` |
| Detail | Rincian transaksi + Edit/Hapus | `screenshots/03-detail.png` |
| Form Edit | Form terisi data existing | `screenshots/04-form-edit.png` |
| Ringkasan | Statistik + grafik Win vs Loss | `screenshots/05-summary.png` |

> Folder `screenshots/` menampung kelima screenshot layar utama yang diambil dari aplikasi berjalan.

## Teknologi

- Flutter 3.50.2 / Dart 3.14.2 (null safety, Material 3).
- `provider` 6.1.5+1 — state management lintas layar.
- `sqflite` 2.4.6 + `path` 1.9.1 — penyimpanan lokal SQLite permanen.
- `material_ui` 1.13.0 — pustaka Material Design yang dipakai Flutter 3.50.
- `flutter_lints` — statis analisis kode.

Versi aplikasi: `1.0.0+1`.

## Cara menjalankan

```bash
flutter pub get
flutter run
```

Verifikasi:

```bash
flutter analyze
flutter test
```

Build APK release:

```bash
flutter build apk --release
```

## Struktur kode

```text
lib/
├── main.dart
├── models/trade_entry.dart
├── services/database_helper.dart
├── providers/trade_provider.dart
├── utils/trade_stats.dart
├── screens/
│   ├── home_screen.dart
│   ├── trade_form_screen.dart
│   ├── trade_detail_screen.dart
│   └── summary_screen.dart
└── widgets/
    ├── trade_card.dart
    └── performance_chart.dart
```

Tabel SQLite `trades`: `id`, `pair`, `position`, `entry_price`, `stop_loss`, `take_profit`, `lot_size`, `pnl`, `trade_date`, `notes`.

## Tautan

- Repositori: https://github.com/kaslana35/-uas-mobile-701240009-tradelog
- APK release: `TradeLog_701240009_v1.0.0.apk` (GitHub Releases `v1.0.0`)
- Video penjelasan: `<tautan YouTube/Google Drive>`

## Sumber & catatan bantuan AI

- Paket pub.dev: `provider`, `sqflite`, `path`, `material_ui`, `flutter_lints` (dokumentasi masing-masing di pub.dev).
- Ikon launcher dibuat khusus dengan Python + Pillow (bukan ikon bawaan Flutter).
- Sebagian besar kerangka kode, struktur folder, dan implementasi dibantu oleh asisten AI, kemudian ditelaah dan dipahami oleh penulis untuk keperluan sesi tanya jawab kode.
