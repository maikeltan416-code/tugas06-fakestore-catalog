import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/network_exception_handler.dart';
import '../repositories/product_repository.dart';
import 'product_state.dart';

/// Mengelola alur pemuatan data produk, filter kategori, pull-to-refresh, dan state error.
class ProductCubit extends Cubit<ProductState> {
  final ProductRepository _repository;

  ProductCubit(this._repository) : super(const ProductInitial());

  /// Memuat produk berdasarkan kategori yang dipilih (default mengikuti kategori aktif).
  Future<void> loadProducts({
    String? category,
    bool forceNotFoundError = false,
  }) async {
    final targetCategory = category ?? state.selectedCategory;
    emit(ProductLoading(selectedCategory: targetCategory));

    try {
      final products = await _repository.getProducts(
        category: targetCategory,
        forceNotFoundError: forceNotFoundError,
      );

      if (isClosed) return;
      emit(
        ProductLoaded(
          products: products,
          selectedCategory: targetCategory,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        ProductError(
          selectedCategory: targetCategory,
          errorMessage: NetworkExceptionHandler.parseError(error),
          isOffline: NetworkExceptionHandler.isOfflineError(error),
          statusCode: NetworkExceptionHandler.extractStatusCode(error),
        ),
      );
    }
  }

  /// Dipanggil saat pengguna memilih chip kategori berbeda.
  Future<void> selectCategory(String category) async {
    await loadProducts(category: category);
  }

  /// Dipanggil oleh gestur Pull-to-Refresh untuk memuat ulang kategori aktif.
  Future<void> refresh() async {
    await loadProducts(category: state.selectedCategory);
  }

  /// Dipanggil oleh tombol 'Coba Lagi' pada layar offline/error.
  Future<void> retry() async {
    await loadProducts(category: state.selectedCategory);
  }
}
