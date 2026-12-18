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

