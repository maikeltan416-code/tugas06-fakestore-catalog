import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tugas_individual06_fakestore_catalog/core/dio_client.dart';
import 'package:tugas_individual06_fakestore_catalog/core/network_exception_handler.dart';
import 'package:tugas_individual06_fakestore_catalog/models/product_model.dart';
import 'package:tugas_individual06_fakestore_catalog/repositories/product_repository.dart';

class _FakeAdapter implements HttpClientAdapter {
  RequestOptions? lastOptions;
  final int statusCode;
  final String body;

  _FakeAdapter({
    required this.statusCode,
    required this.body,
  });

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('ProductModel Null-Safe Deserialization', () {
    test('mampu mem-parsing harga int dan rating.rate int tanpa error tipe', () {
      final json = <String, dynamic>{
        'id': 1,
        'title': 'Tas Laptop Kampus',
        'price': 100,
        'description': 'Tas tahan air ukuran 15 inci.',
        'category': "men's clothing",
        'image': 'https://fakestoreapi.com/img/sample.png',
        'rating': <String, dynamic>{
          'rate': 4,
          'count': 120,
        },
      };

      final product = ProductModel.fromJson(json);

      expect(product.id, 1);
      expect(product.price, 100.0);
      expect(product.rating.rate, 4.0);
      expect(product.rating.count, 120);
      expect(product.formattedPrice, r'$100.00');
    });

    test('mampu mem-parsing harga double dan fallback aman saat field null', () {
      final json = <String, dynamic>{
        'id': null,
        'title': null,
        'price': 109.95,
        'description': '',
        'category': null,
        'image': null,
        'rating': null,
      };

      final product = ProductModel.fromJson(json);

      expect(product.id, 0);
      expect(product.title, 'Produk Tanpa Judul');
      expect(product.price, 109.95);
      expect(product.rating.rate, 0.0);
      expect(product.rating.count, 0);
      expect(product.image, '');
    });
  });

  group('DioClient Interceptor & ProductRepository', () {
    test('menyisipkan header X-App-Version dan mem-parsing daftar produk', () async {
      final adapter = _FakeAdapter(
        statusCode: 200,
        body: '[{"id":10,"title":"SSD 1TB","price":109,"description":"Cepat","category":"electronics","image":"https://example.com/ssd.png","rating":{"rate":4.8,"count":319}}]',
      );
      final dioClient = DioClient(
        appVersion: '1.0.0',
        httpClientAdapter: adapter,
      );
      final repo = ProductRepository(dioClient);

      final items = await repo.getProducts(category: 'electronics');

      expect(adapter.lastOptions?.headers['X-App-Version'], '1.0.0');
      expect(adapter.lastOptions?.path, '/products/category/electronics');
      expect(items.length, 1);
      expect(items.first.title, 'SSD 1TB');
      expect(items.first.price, 109.0);
      expect(items.first.rating.rate, 4.8);
    });

    test('membentuk endpoint semua produk dan kategori ter-encode dengan benar', () {
      expect(ProductRepository.resolveEndpoint(), '/products');
      expect(
        ProductRepository.resolveEndpoint(category: 'jewelery'),
        '/products/category/jewelery',
      );
      expect(
        ProductRepository.resolveEndpoint(category: "men's clothing"),
        "/products/category/men's%20clothing",
      );
      expect(
        ProductRepository.resolveEndpoint(category: "women's clothing"),
        "/products/category/women's%20clothing",
      );
      expect(
        ProductRepository.resolveEndpoint(forceNotFoundError: true),
        '/products-endpoint-salah-404',
      );
    });
  });

  group('NetworkExceptionHandler', () {
    final options = RequestOptions(path: '/products');

    test('mendeteksi connectionError sebagai kondisi offline', () {
      final err = DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );

      expect(NetworkExceptionHandler.isOfflineError(err), isTrue);
      expect(
        NetworkExceptionHandler.parseError(err),
        contains('Tidak ada koneksi internet'),
      );
    });

    test('mendeteksi SocketException di dalam DioExceptionType.unknown sebagai offline', () {
      final err = DioException(
        requestOptions: options,
        type: DioExceptionType.unknown,
        error: 'SocketException: Failed host lookup: fakestoreapi.com',
      );

      expect(NetworkExceptionHandler.isOfflineError(err), isTrue);
    });

    test('memetakan status HTTP 404 dan 500 ke pesan ramah pengguna', () {
      final err404 = DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(requestOptions: options, statusCode: 404),
      );
      final err500 = DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(requestOptions: options, statusCode: 500),
      );

      expect(NetworkExceptionHandler.extractStatusCode(err404), 404);
      expect(NetworkExceptionHandler.parseError(err404), contains('404'));
      expect(NetworkExceptionHandler.parseError(err500), contains('500'));
    });

    test('memetakan connectionTimeout ke pesan timeout ramah pengguna', () {
      final errTimeout = DioException(
        requestOptions: options,
        type: DioExceptionType.connectionTimeout,
      );

      expect(NetworkExceptionHandler.isOfflineError(errTimeout), isFalse);
      expect(NetworkExceptionHandler.parseError(errTimeout), contains('Timeout'));
    });
  });
}
