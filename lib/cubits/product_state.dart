import '../models/product_model.dart';
import '../repositories/product_repository.dart';

/// Base sealed class untuk seluruh state pemuatan katalog produk.
sealed class ProductState {
  final String selectedCategory;

  const ProductState({
    this.selectedCategory = ProductRepository.allCategoryKey,
  });
}

final class ProductInitial extends ProductState {
  const ProductInitial({
    super.selectedCategory = ProductRepository.allCategoryKey,
  });
}

final class ProductLoading extends ProductState {
  const ProductLoading({
    required super.selectedCategory,
  });
}

final class ProductLoaded extends ProductState {
  final List<ProductModel> products;

  const ProductLoaded({
    required this.products,
    required super.selectedCategory,
  });
}

final class ProductError extends ProductState {
  final String errorMessage;
  final bool isOffline;
  final int? statusCode;

  const ProductError({
    required this.errorMessage,
    required super.selectedCategory,
    this.isOffline = false,
    this.statusCode,
  });
}
