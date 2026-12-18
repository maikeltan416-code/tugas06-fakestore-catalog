# Tugas Individual Praktikum 06 — Katalog Produk E-Commerce (FakeStore API)

Aplikasi Flutter untuk mengintegrasikan REST API publik **FakeStore** (`https://fakestoreapi.com`) menggunakan `dio: ^5.7.0` dan `flutter_bloc: ^8.1.6` dengan pendekatan **Input – Proses – Output (IPO)**.

## Struktur Direktori
```text
tugas_individual06_fakestore_catalog/
├── pubspec.yaml
├── analysis_options.yaml
├── README.md
├── lib/
│   ├── main.dart
│   ├── core/
│   │   ├── app_colors.dart
│   │   ├── dio_client.dart
│   │   └── network_exception_handler.dart
│   ├── models/
│   │   └── product_model.dart
│   ├── repositories/
│   │   └── product_repository.dart
│   ├── cubits/
│   │   ├── product_state.dart
│   │   └── product_cubit.dart
│   ├── pages/
│   │   ├── product_catalog_page.dart
│   │   └── product_detail_page.dart
│   └── widgets/
│       ├── category_filter_bar.dart
│       ├── product_card.dart
│       └── error_state_view.dart
└── test/
    └── product_app_test.dart
```

## Cara Menjalankan Proyek
1. Buat proyek Flutter baru (agar folder platform `android/` sesuai versi Flutter lokal):
   ```bash
   flutter create --org com.kampus.trpl tugas06_fakestore
   ```
2. Salin seluruh folder `lib/`, `test/`, serta file `pubspec.yaml` dan `analysis_options.yaml` dari arsip ZIP ini ke dalam folder `tugas06_fakestore` (timpa berkas bawaan).
3. Pasang dependensi, periksa lint, dan jalankan unit test:
   ```bash
   cd tugas06_fakestore
   flutter pub get
   flutter analyze
   flutter test
   ```
4. Jalankan ke perangkat Android fisik (USB Debugging) atau emulator:
   ```bash
   flutter run
   ```

## Skenario Pengujian & Video Demo (Maks. 10 Menit)
1. Tunjukkan katalog produk termuat dari `GET /products` ke `GridView.builder` 2 kolom.
2. Coba filter kategori: `All`, `Electronics`, `Jewelery`, `Men's Clothing`, `Women's Clothing`, serta lakukan **Pull-to-Refresh**.
3. Ketuk salah satu kartu produk untuk membuka halaman **Detail Produk** (deskripsi lengkap, harga, rating, kategori).
4. Tampilkan log **Interceptor** pada Debug Console (`[HTTP REQUEST]`, `X-App-Version: 1.0.0`, `[HTTP RESPONSE]`, kode status HTTP, waktu ms).
5. Aktifkan **Airplane Mode** -> tarik refresh / ganti kategori -> tampil layar **Koneksi Terputus** -> matikan Airplane Mode -> tekan **Coba Lagi** hingga produk kembali muncul.
6. (Opsional) Ketuk ikon `error_outline` di kanan atas AppBar untuk mensimulasikan **HTTP 404**, lalu tekan **Coba Lagi**.
