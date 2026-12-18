import 'package:dio/dio.dart';

/// Menerjemahkan error jaringan/DioException menjadi pesan yang ramah pengguna.
class NetworkExceptionHandler {
  NetworkExceptionHandler._();

  /// Menentukan apakah error disebabkan oleh koneksi perangkat terputus / offline.
  static bool isOfflineError(Object error) {
    if (error is! DioException) {
      return false;
    }

    if (error.type == DioExceptionType.connectionError) {
      return true;
    }

    if (error.type == DioExceptionType.unknown) {
      final detail = '${error.error ?? ''} ${error.message ?? ''}'.toLowerCase();
      return detail.contains('socketexception') ||
          detail.contains('failed host lookup') ||
          detail.contains('network is unreachable') ||
          detail.contains('connection refused');
    }

    return false;
  }

  /// Mengembalikan kode status HTTP apabila tersedia pada respon error.
  static int? extractStatusCode(Object error) {
    if (error is DioException) {
      return error.response?.statusCode;
    }
    return null;
  }

  /// Menghasilkan pesan error yang aman ditampilkan ke antarmuka pengguna.
  static String parseError(Object error) {
    if (error is DioException) {
      if (isOfflineError(error)) {
        return 'Tidak ada koneksi internet. Pastikan Wi-Fi atau data seluler aktif, lalu coba lagi.';
      }

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Koneksi habis waktu (Timeout). Periksa kecepatan internet Anda dan coba lagi.';
        case DioExceptionType.badCertificate:
          return 'Sertifikat keamanan server tidak valid. Hubungi administrator.';
        case DioExceptionType.cancel:
          return 'Permintaan ke server dibatalkan.';
        case DioExceptionType.badResponse:
          final code = error.response?.statusCode;
          return switch (code) {
            400 => 'Permintaan tidak valid (HTTP 400 Bad Request).',
            401 => 'Sesi tidak sah atau kedaluwarsa. Silakan login ulang (HTTP 401).',
            403 => 'Akses ke layanan ditolak (HTTP 403 Forbidden).',
            404 => 'Data atau endpoint tidak ditemukan di server (HTTP 404).',
            500 || 502 || 503 =>
              'Terjadi gangguan pada server pusat (HTTP $code). Silakan coba beberapa saat lagi.',
            _ => 'Server mengembalikan galat dengan kode status: ${code ?? 'tidak diketahui'}.',
          };
        case DioExceptionType.connectionError:
          return 'Tidak ada koneksi internet. Pastikan Wi-Fi atau data seluler aktif, lalu coba lagi.';
        default:
          if (error.type.name.toLowerCase().contains('timeout')) {
            return 'Koneksi habis waktu (Timeout). Periksa kecepatan internet Anda dan coba lagi.';
          }
          return 'Terjadi kesalahan jaringan yang tidak terduga. Silakan coba lagi.';
      }
    }

    if (error is FormatException) {
      return 'Format data produk dari server tidak sesuai. Silakan muat ulang.';
    }

    return 'Terjadi kesalahan internal aplikasi. Silakan coba kembali.';
  }
}
