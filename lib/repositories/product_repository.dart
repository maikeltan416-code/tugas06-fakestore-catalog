import '../core/dio_client.dart';
import '../models/product_model.dart';

/// Repository yang menjadi jembatan antara DioClient dan Cubit.
class ProductRepository {
  static const String allCategoryKey = 'all';

  /// Daftar kategori resmi sesuai endpoint FakeStore API.
  static const List<MapEntry<String, String>> categories = <MapEntry<String, String>>[
    MapEntry<String, String>(allCategoryKey, 'All'),
    MapEntry<String, String>('electronics', 'Electronics'),
    MapEntry<String, String>('jewelery', 'Jewelery'),
    MapEntry<String, String>("men's clothing", "Men's Clothing"),
    MapEntry<String, String>("women's clothing", "Women's Clothing"),
  ];

  final DioClient _dioClient;

  ProductRepository(this._dioClient);

  /// Menentukan endpoint berdasarkan kategori aktif (atau endpoint salah untuk uji 404).
  static String resolveEndpoint({
    String category = allCategoryKey,
    bool forceNotFoundError = false,
  }) {
    if (forceNotFoundError) {
      return '/products-endpoint-salah-404';
    }
    if (category == allCategoryKey || category.trim().isEmpty) {
      return '/products';
    }
    return '/products/category/${Uri.encodeComponent(category)}';
  }

  /// Mengambil daftar produk dari FakeStore API lalu memetakannya ke List<ProductModel>.
  Future<List<ProductModel>> getProducts({
    String category = allCategoryKey,
    bool forceNotFoundError = false,
  }) async {
    final endpoint = resolveEndpoint(
      category: category,
      forceNotFoundError: forceNotFoundError,
    );

    final response = await _dioClient.client.get<dynamic>(endpoint);
    final rawData = response.data;

    if (rawData is! List<dynamic>) {
      throw const FormatException('Respon API produk bukan berbentuk List JSON.');
    }

    final products = <ProductModel>[];
    for (final item in rawData) {
      if (item is Map<String, dynamic>) {
        products.add(ProductModel.fromJson(item));
      } else if (item is Map) {
        products.add(ProductModel.fromJson(Map<String, dynamic>.from(item)));
      }
    }
    return products;
  }
}
