import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../models/order.dart';
import 'api_client.dart';

class OrderService {
  final ApiClient _apiClient = ApiClient();

  /// Checkout - Create order from cart with payment proof
  /// [deliveryMethod] - 'pickup' atau 'delivery'
  /// [imageBytes] - Bytes dari file gambar (support web & mobile)
  /// [fileName] - Nama file gambar
  Future<OrderModel> checkout({
    required String deliveryMethod,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    try {
      final formData = FormData.fromMap({
        'deliveryMethod': deliveryMethod,
        'proof': MultipartFile.fromBytes(
          imageBytes,
          filename: fileName,
        ),
      });

      final response = await _apiClient.dio.post(
        '/orders/checkout',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final checkoutResponse = CheckoutResponse.fromJson(
          response.data as Map<String, dynamic>,
        );
        if (checkoutResponse.data != null) {
          return checkoutResponse.data!;
        }
        throw Exception('Data order tidak ditemukan');
      } else {
        throw Exception('Gagal melakukan checkout');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Handle DioException dan convert ke user-friendly message
  Exception _handleDioError(DioException error) {
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;

      if (statusCode == 401) {
        return Exception('Sesi Anda telah berakhir. Silakan login kembali');
      }

      if (statusCode == 400) {
        final message = data is Map<String, dynamic>
            ? data['message'] ?? 'Data tidak valid'
            : 'Data tidak valid';
        return Exception(message);
      }

      if (statusCode == 404) {
        return Exception('Cart kosong atau tidak ditemukan');
      }

      if (statusCode != null && statusCode >= 400 && statusCode < 500) {
        final message = data is Map<String, dynamic>
            ? data['message'] ?? 'Gagal melakukan checkout'
            : 'Gagal melakukan checkout';
        return Exception(message);
      }

      if (statusCode != null && statusCode >= 500) {
        return Exception('Terjadi kesalahan server');
      }
    }

    if (error.type == DioExceptionType.connectionTimeout) {
      return Exception('Koneksi timeout. Silakan coba lagi');
    }

    if (error.type == DioExceptionType.receiveTimeout) {
      return Exception('Koneksi timeout saat menerima data');
    }

    if (error.type == DioExceptionType.connectionError) {
      return Exception('Tidak dapat terhubung ke server');
    }

    return Exception('Terjadi kesalahan tidak terduga');
  }
}
