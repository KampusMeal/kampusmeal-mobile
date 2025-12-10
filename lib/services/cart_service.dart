import 'package:dio/dio.dart';
import '../models/cart.dart';
import 'api_client.dart';

/// Custom exception untuk token expired
class TokenExpiredException implements Exception {
  final String message;
  TokenExpiredException(this.message);
  
  @override
  String toString() => message;
}

class CartService {
  final ApiClient _apiClient = ApiClient();

  /// Add item to cart
  /// Returns CartData atau throw exception jika gagal
  Future<CartData?> addItemToCart({
    required String menuItemId,
    int quantity = 1,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        '/cart/items',
        data: {
          'menuItemId': menuItemId,
          'quantity': quantity,
        },
      );

      if (response.statusCode == 200) {
        final cartResponse = CartResponse.fromJson(response.data as Map<String, dynamic>);
        return cartResponse.data;
      } else {
        throw Exception('Gagal menambahkan item ke cart');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get current user's cart
  /// Returns CartData atau null jika cart kosong
  Future<CartData?> getCart() async {
    try {
      final response = await _apiClient.dio.get('/cart');

      if (response.statusCode == 200) {
        final cartResponse = CartResponse.fromJson(response.data as Map<String, dynamic>);
        return cartResponse.data;
      } else {
        throw Exception('Gagal mengambil data cart');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Update item quantity in cart
  /// Returns CartData atau throw exception jika gagal
  Future<CartData?> updateItemQuantity({
    required String menuItemId,
    required int quantity,
  }) async {
    try {
      final response = await _apiClient.dio.patch(
        '/cart/items/$menuItemId',
        data: {
          'quantity': quantity,
        },
      );

      if (response.statusCode == 200) {
        final cartResponse = CartResponse.fromJson(response.data as Map<String, dynamic>);
        return cartResponse.data;
      } else {
        throw Exception('Gagal mengupdate quantity');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Remove item from cart
  /// Returns true jika berhasil
  Future<bool> removeItemFromCart(String menuItemId) async {
    try {
      final response = await _apiClient.dio.delete('/cart/items/$menuItemId');

      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception('Gagal menghapus item dari cart');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ==================== ERROR HANDLER ====================

  /// Handle DioException dan convert ke user-friendly message
  Exception _handleDioError(DioException error) {
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;

      // 401 Unauthorized - Token expired
      if (statusCode == 401) {
        return TokenExpiredException('Sesi Anda telah berakhir. Silakan login kembali');
      }

      // 404 Not Found
      if (statusCode == 404) {
        return Exception('Cart tidak ditemukan');
      }

      // 4xx Client Error
      if (statusCode != null && statusCode >= 400 && statusCode < 500) {
        final message = data is Map<String, dynamic> 
            ? data['message'] ?? 'Gagal memproses cart'
            : 'Gagal memproses cart';
        return Exception(message);
      }

      // 5xx Server Error
      if (statusCode != null && statusCode >= 500) {
        return Exception('Terjadi kesalahan server');
      }
    }

    // Network errors
    if (error.type == DioExceptionType.connectionTimeout) {
      return Exception('Koneksi timeout. Silakan coba lagi');
    }

    if (error.type == DioExceptionType.receiveTimeout) {
      return Exception('Koneksi timeout saat menerima data');
    }

    if (error.type == DioExceptionType.connectionError) {
      return Exception('Tidak dapat terhubung ke server. Periksa koneksi internet Anda');
    }

    return Exception('Terjadi kesalahan tidak terduga');
  }
}
