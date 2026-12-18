import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/app_colors.dart';
import '../cubits/product_cubit.dart';
import '../cubits/product_state.dart';
import '../models/product_model.dart';
import '../repositories/product_repository.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/error_state_view.dart';
import '../widgets/product_card.dart';
import 'product_detail_page.dart';

/// Halaman utama katalog produk e-commerce terintegrasi FakeStore API.
class ProductCatalogPage extends StatelessWidget {
  const ProductCatalogPage({super.key});

  String _categoryDisplayName(String key) {
    for (final entry in ProductRepository.categories) {
      if (entry.key == key) return entry.value;
    }
    return key;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Katalog Produk',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: <Widget>[
          // Tombol opsional untuk menguji penanganan HTTP 404 saat demonstrasi.
          IconButton(
            tooltip: 'Simulasi HTTP 404',
            icon: const Icon(Icons.error_outline_rounded),
            onPressed: () {
              context.read<ProductCubit>().loadProducts(
                    forceNotFoundError: true,
                  );
            },
          ),
          IconButton(
            tooltip: 'Muat Ulang',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => context.read<ProductCubit>().refresh(),
          ),
        ],
      ),
      body: BlocBuilder<ProductCubit, ProductState>(
        builder: (context, state) {
          return Column(
            children: <Widget>[
              CategoryFilterBar(
                selectedCategory: state.selectedCategory,
                onCategorySelected: (category) {
                  context.read<ProductCubit>().selectCategory(category);
                },
              ),
              const Divider(height: 1, color: AppColors.borderSoft),
              Expanded(
                child: _buildBodyContent(context, state),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBodyContent(BuildContext context, ProductState state) {
    return switch (state) {
      ProductInitial() => const SizedBox.shrink(),
      ProductLoading() => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 12),
              Text(
                'Mengambil katalog produk...',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ProductLoaded(products: final products, selectedCategory: final category) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: Text(
                'Menampilkan ${products.length} produk • '
                '${_categoryDisplayName(category)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => context.read<ProductCubit>().refresh(),
                child: products.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const <Widget>[
                          SizedBox(height: 120),
                          Center(
                            child: Text(
                              'Belum ada produk pada kategori ini.',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      )
                    : GridView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(14, 8, 14, 18),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.64,
                        ),
                        itemCount: products.length,
                        itemBuilder: (BuildContext context, int index) {
                          final ProductModel product = products[index];
                          return ProductCard(
                            product: product,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      ProductDetailPage(product: product),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ProductError(
        errorMessage: final msg,
        isOffline: final isOffline,
        statusCode: final statusCode,
      ) =>
        ErrorStateView(
          message: msg,
          isOffline: isOffline,
          statusCode: statusCode,
          onRetry: () => context.read<ProductCubit>().retry(),
        ),
    };
  }
}
