import 'package:dio/dio.dart';
import '../models/order.dart';
import 'api_client.dart';

class OrderService {
  final ApiClient _apiClient = ApiClient();

  /// Get order history
  Future<List<OrderHistoryItem>> getOrderHistory() async {
    try {
      final response = await _apiClient.dio.get('/orders');

      if (response.statusCode == 200) {
        final data = response.data;
        
        // Handle response structure: {success, statusCode, message, data: [...]}
        List<dynamic> ordersJson;
        if (data is Map<String, dynamic>) {
          // If response has data field
          if (data['data'] is List) {
            ordersJson = data['data'] as List;
          } else {
            ordersJson = [];
          }
        } else if (data is List) {
          // If response is directly a list
          ordersJson = data;
        } else {
          ordersJson = [];
        }

        return ordersJson
            .map((json) => OrderHistoryItem.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Gagal mengambil riwayat pesanan');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Checkout - Create order from cart with payment proof
  /// [deliveryMethod] - 'pickup' atau 'delivery'
  /// [imageBytes] - Bytes dari file gambar
  /// [fileName] - Nama file gambar
  Future<OrderModel> checkout({
    required String deliveryMethod,
    required List<int> imageBytes,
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

  /// Handle DioException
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
        return Exception('Data tidak ditemukan');
      }

      if (statusCode != null && statusCode >= 400 && statusCode < 500) {
        final message = data is Map<String, dynamic>
            ? data['message'] ?? 'Terjadi kesalahan'
            : 'Terjadi kesalahan';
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
