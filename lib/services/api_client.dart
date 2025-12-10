import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../utils/token_storage.dart';

/// Centralized API Client dengan Dio
/// - Auto attach token ke setiap request via interceptor
/// - Centralized error handling
/// - Logging untuk development
class ApiClient {
  late final Dio _dio;

  // Base URL dari environment
  final String baseUrl = dotenv.env['API_BASE_URL'] ?? 
      'https://api-kampusmeal.fajrifarid.com/api/v1';

  ApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add interceptors
    _dio.interceptors.add(_authInterceptor());
    _dio.interceptors.add(_loggingInterceptor());
  }

  /// Get Dio instance untuk digunakan di services
  Dio get dio => _dio;

  // ==================== AUTH INTERCEPTOR ====================

  /// Interceptor untuk attach token ke setiap request
  Interceptor _authInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Get token from secure storage
        final token = await TokenStorage.getToken();

        if (token != null && token.isNotEmpty) {
          // Attach token ke Authorization header
          options.headers['Authorization'] = 'Bearer $token';
          
          // Debug log (only first 30 chars for security)
          final tokenPreview = token.length > 30 
              ? '${token.substring(0, 30)}...' 
              : token;
          print('✅ Token attached: Bearer $tokenPreview');
        } else {
          print('⚠️ No token found in storage');
        }

        return handler.next(options);
      },
      onError: (error, handler) async {
        // Handle 401 Unauthorized
        if (error.response?.statusCode == 401) {
          print('🚨 Unauthorized (401)! Token expired or invalid');
          
          // Clear token dari storage
          await TokenStorage.clearAll();
          
          // Note: Navigation harus dilakukan di UI layer (service tidak boleh navigate)
          // UI layer harus listen ke error 401 dan redirect ke login
        }

        return handler.next(error);
      },
    );
  }

  // ==================== LOGGING INTERCEPTOR ====================

  /// Interceptor untuk logging (development only)
  Interceptor _loggingInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        print('📤 REQUEST: ${options.method} ${options.path}');
        if (options.queryParameters.isNotEmpty) {
          print('📤 Query: ${options.queryParameters}');
        }
        if (options.data != null) {
          print('📤 Body: ${options.data}');
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('📥 RESPONSE: ${response.statusCode} ${response.requestOptions.path}');
        print('📥 Data: ${response.data}');
        return handler.next(response);
      },
      onError: (error, handler) {
        print('❌ ERROR: ${error.response?.statusCode} ${error.requestOptions.path}');
        print('❌ Message: ${error.message}');
        if (error.response?.data != null) {
          print('❌ Response Data: ${error.response?.data}');
        }
        return handler.next(error);
      },
    );
  }
}
