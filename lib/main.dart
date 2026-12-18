import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/app_colors.dart';
import 'core/dio_client.dart';
import 'cubits/product_cubit.dart';
import 'pages/product_catalog_page.dart';
import 'repositories/product_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Satu instance DioClient terpusat (tidak dibuat ulang di dalam widget UI).
  final dioClient = DioClient(
    appVersion: '1.0.0',
  );
  final productRepository = ProductRepository(dioClient);

  runApp(
    FakeStoreCatalogApp(repository: productRepository),
  );
}

/// Root widget aplikasi katalog e-commerce FakeStore.
class FakeStoreCatalogApp extends StatelessWidget {
  final ProductRepository repository;

  const FakeStoreCatalogApp({
    super.key,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Katalog Produk FakeStore',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.accentAmber,
          surface: AppColors.surface,
        ),
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
      ),
      home: BlocProvider<ProductCubit>(
        create: (_) => ProductCubit(repository)..loadProducts(),
        child: const ProductCatalogPage(),
      ),
    );
  }
}
