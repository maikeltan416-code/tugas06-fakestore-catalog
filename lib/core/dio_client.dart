import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// HTTP Client terpusat berbasis Dio dengan BaseOptions dan InterceptorsWrapper.
///
/// Mengatur:
/// - Base URL ke FakeStore API (https://fakestoreapi.com)
/// - Timeout koneksi, kirim, dan terima (masing-masing 10 detik)
/// - Injeksi header simulasi `X-App-Version` (dan opsional `Authorization`)
/// - Logging terstruktur beserta waktu eksekusi request ke Debug Console
class DioClient {
  static const String defaultBaseUrl = 'https://fakestoreapi.com';
  static const String _startTimeKey = 'requestStartTimeMs';

  late final Dio _dio;
  final String appVersion;
  final String? token;

  DioClient({
    this.appVersion = '1.0.0',
    this.token,
    String baseUrl = defaultBaseUrl,
    HttpClientAdapter? httpClientAdapter,
  }) {
    // [INPUT] Konfigurasi terpusat BaseOptions (headers mutable agar aman di-modify interceptor)
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
        headers: <String, dynamic>{
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    if (httpClientAdapter != null) {
      _dio.httpClientAdapter = httpClientAdapter;
    }

    // [PROSES] Pipeline Interceptor untuk Header Injection & Logging waktu eksekusi
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          options.extra[_startTimeKey] = DateTime.now().millisecondsSinceEpoch;
          options.headers['X-App-Version'] = appVersion;

          final authToken = token;
          if (authToken != null && authToken.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $authToken';
          }

          debugPrint(
            '[HTTP REQUEST] ${options.method} ${options.uri} '
            '| X-App-Version: ${options.headers['X-App-Version']}',
          );
          return handler.next(options);
        },
        onResponse: (Response<dynamic> response, ResponseInterceptorHandler handler) {
          final elapsedMs = _calculateElapsedMs(response.requestOptions);
          debugPrint(
            '[HTTP RESPONSE] ${response.statusCode} '
            '${response.requestOptions.path} '
            '| Waktu: ${elapsedMs}ms',
          );
          return handler.next(response);
        },
        onError: (DioException err, ErrorInterceptorHandler handler) {
          final elapsedMs = _calculateElapsedMs(err.requestOptions);
          final status = err.response?.statusCode?.toString() ?? 'N/A';
          debugPrint(
            '[DIO ERROR] Status: $status | Tipe: ${err.type.name} '
            '| Path: ${err.requestOptions.path} | Waktu: ${elapsedMs}ms '
            '| Pesan: ${err.message ?? '-'}',
          );
          return handler.next(err);
        },
      ),
    );
  }

  int _calculateElapsedMs(RequestOptions options) {
    final rawStart = options.extra[_startTimeKey];
    if (rawStart is int) {
      return DateTime.now().millisecondsSinceEpoch - rawStart;
    }
    return 0;
  }

  Dio get client => _dio;
}
