import 'package:dio/dio.dart';
import '../models/stall.dart';
import '../models/stall_detail.dart';
import 'api_client.dart';

/// Custom exception untuk token expired
class TokenExpiredException implements Exception {
  final String message;
  TokenExpiredException(this.message);
  
  @override
  String toString() => message;
}

class StallService {
  final ApiClient _apiClient = ApiClient();

  /// Get all stalls dengan pagination dan filter
  /// Returns StallResponse atau throw exception jika gagal
  /// 
  /// Token akan otomatis ter-attach via ApiClient interceptor
  Future<StallResponse> getStalls({
    int page = 1,
    int limit = 10,
    String sortBy = 'rating',
    String sortOrder = 'desc',
    String? search,
    String? category,
    double? minRating,
    String? foodTypes,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
        'sortBy': sortBy,
        'sortOrder': sortOrder,
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      if (minRating != null) {
        queryParams['minRating'] = minRating;
      }
      if (foodTypes != null && foodTypes.isNotEmpty) {
        queryParams['foodTypes'] = foodTypes;
      }

      // Request dengan Dio - token otomatis ter-attach via interceptor
      final response = await _apiClient.dio.get(
        '/stalls',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        return StallResponse.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Gagal mengambil data warung');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get single stall by ID (untuk detail page)
  /// 
  /// Token akan otomatis ter-attach via ApiClient interceptor
  Future<StallDetail> getStallById(String id) async {
    try {
      // Request dengan Dio - token otomatis ter-attach via interceptor
      final response = await _apiClient.dio.get('/stalls/$id');

      if (response.statusCode == 200) {
        final responseData = StallDetailResponse.fromJson(response.data as Map<String, dynamic>);
        return responseData.data;
      } else {
        throw Exception('Gagal mengambil data warung');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ==================== ERROR HANDLER ====================

  /// Handle DioException dan convert ke user-friendly message
  Exception _handleDioError(DioException error) {
    // Check response
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;

      // 401 Unauthorized - Token expired
      if (statusCode == 401) {
        return TokenExpiredException('Sesi Anda telah berakhir. Silakan login kembali');
      }

      // 404 Not Found
      if (statusCode == 404) {
        return Exception('Warung tidak ditemukan');
      }

      // 4xx Client Error
      if (statusCode != null && statusCode >= 400 && statusCode < 500) {
        final message = data is Map<String, dynamic> 
            ? data['message'] ?? 'Gagal mengambil data warung'
            : 'Gagal mengambil data warung';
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

    // Unknown error
    return Exception('Terjadi kesalahan tidak terduga');
  }
}
