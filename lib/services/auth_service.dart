import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class AuthService {
  final String baseUrl =
      dotenv.env['API_BASE_URL'] ??
      'https://api-kampusmeal.fajrifarid.com/api/v1';

  /// Register user baru ke backend
  /// Returns: {success: bool, message: String, data: Map?}
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      // 1. Setup request
      final url = Uri.parse('$baseUrl/auth/register');
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
      final body = jsonEncode({
        'username': username,
        'email': email,
        'password': password,
        'confirmPassword': confirmPassword,
      });

      // 2. POST request dengan timeout 15 detik
      final response = await http
          .post(url, headers: headers, body: body)
          .timeout(const Duration(seconds: 15));

      // 3. Parse response
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      // 4. Handle response berdasarkan status code
      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Success (200-299)
        return {
          'success': true,
          'message': responseData['message'] ?? 'Registrasi berhasil',
          'data': responseData['user'],
        };
      } else if (response.statusCode >= 400 && response.statusCode < 500) {
        // Client Error (400-499) - Validation atau Conflict
        return {
          'success': false,
          'message': _extractErrorMessage(responseData),
        };
      } else {
        // Server Error (500+)
        return {
          'success': false,
          'message': 'Terjadi kesalahan server, silakan coba lagi nanti',
        };
      }
    } on SocketException {
      // Network error - tidak ada koneksi internet
      return {
        'success': false,
        'message':
            'Tidak dapat terhubung ke server. Periksa koneksi internet Anda',
      };
    } on TimeoutException {
      // Request timeout
      return {
        'success': false,
        'message': 'Koneksi timeout. Silakan coba lagi',
      };
    } on FormatException {
      // JSON parse error
      return {
        'success': false,
        'message': 'Terjadi kesalahan dalam memproses data',
      };
    } catch (e) {
      // Unknown error - jangan expose detail error
      return {
        'success': false,
        'message': 'Terjadi kesalahan tidak terduga. Silakan coba lagi',
      };
    }
  }

  /// Extract dan filter error message dari response backend
  String _extractErrorMessage(Map<String, dynamic> responseData) {
    final message = responseData['message'];

    // Jika message adalah array (multiple validation errors)
    if (message is List && message.isNotEmpty) {
      // Ambil error pertama saja untuk simplicity
      return _filterErrorMessage(message.first.toString());
    }

    // Jika message adalah string
    if (message is String) {
      return _filterErrorMessage(message);
    }

    // Fallback jika format tidak sesuai
    return 'Terjadi kesalahan, silakan coba lagi';
  }

  /// Login user ke backend
  /// Returns: {success: bool, message: String, token: String?, user: Map?}
  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    try {
      // 1. Setup request
      final url = Uri.parse('$baseUrl/auth/login');
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
      final body = jsonEncode({
        'identifier': identifier,
        'password': password,
      });

      // 2. POST request dengan timeout 15 detik
      final response = await http
          .post(url, headers: headers, body: body)
          .timeout(const Duration(seconds: 15));

      // 3. Parse response
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      // 4. Handle response berdasarkan status code
      if (response.statusCode == 200) {
        // Success - Login berhasil
        return {
          'success': true,
          'message': responseData['message'] ?? 'Login berhasil',
          'token': responseData['token'],
          'user': responseData['user'],
        };
      } else if (response.statusCode == 401) {
        // Unauthorized - Email/Username atau password salah
        return {
          'success': false,
          'message': 'Email/Username atau password salah',
        };
      } else if (response.statusCode >= 400 && response.statusCode < 500) {
        // Client Error (400-499) - Validation error
        return {
          'success': false,
          'message': _extractErrorMessage(responseData),
        };
      } else {
        // Server Error (500+)
        return {
          'success': false,
          'message': 'Terjadi kesalahan server, silakan coba lagi nanti',
        };
      }
    } on SocketException {
      // Network error - tidak ada koneksi internet
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda',
      };
    } on TimeoutException {
      // Request timeout
      return {
        'success': false,
        'message': 'Koneksi timeout. Silakan coba lagi',
      };
    } on FormatException {
      // JSON parse error
      return {
        'success': false,
        'message': 'Terjadi kesalahan dalam memproses data',
      };
    } catch (e) {
      // Unknown error - jangan expose detail error
      return {
        'success': false,
        'message': 'Terjadi kesalahan tidak terduga. Silakan coba lagi',
      };
    }
  }

  /// Logout user dari backend (invalidate token di Firebase)
  /// Returns: {success: bool, message: String}
  /// Note: Selalu return success karena logout harus berhasil dari perspektif user
  Future<Map<String, dynamic>> logout({
    required String token,
  }) async {
    try {
      // 1. Setup request
      final url = Uri.parse('$baseUrl/auth/logout');
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

      // 2. POST request dengan timeout (BODY KOSONG)
      final response = await http
          .post(url, headers: headers)
          .timeout(const Duration(seconds: 10));

      // 3. Parse response
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      // 4. Handle response
      if (response.statusCode == 200) {
        // Success - Token invalidated di Firebase
        return {
          'success': true,
          'message': responseData['message'] ?? 'Logout berhasil',
        };
      } else if (response.statusCode == 401) {
        // Token invalid/expired - tetap anggap sukses
        // Karena tujuan logout adalah clear session
        return {
          'success': true,
          'message': 'Logout berhasil',
        };
      } else {
        // Server error - tetap lanjutkan logout di client
        return {
          'success': true,
          'message': 'Logout berhasil',
        };
      }
    } on SocketException {
      // Network error - tetap lanjutkan logout di client
      return {
        'success': true,
        'message': 'Logout berhasil',
      };
    } on TimeoutException {
      // Timeout - tetap lanjutkan logout di client
      return {
        'success': true,
        'message': 'Logout berhasil',
      };
    } on FormatException {
      // JSON parse error - tetap lanjutkan logout di client
      return {
        'success': true,
        'message': 'Logout berhasil',
      };
    } catch (e) {
      // Any error - tetap lanjutkan logout di client
      return {
        'success': true,
        'message': 'Logout berhasil',
      };
    }
  }

  /// Filter error message untuk keamanan
  /// Hanya tampilkan error yang user-friendly
  String _filterErrorMessage(String message) {
    // Map error messages yang diizinkan untuk ditampilkan
    final allowedErrors = {
      // Zod validation errors
      'Username wajib diisi': 'Username wajib diisi',
      'Username minimal 3 karakter': 'Username minimal 3 karakter',
      'Username maksimal 20 karakter': 'Username maksimal 20 karakter',
      'Username hanya boleh huruf, angka, dan underscore':
          'Username hanya boleh huruf, angka, dan underscore',
      'Email wajib diisi': 'Email wajib diisi',
      'Format email tidak valid': 'Format email tidak valid',
      'Password wajib diisi': 'Password wajib diisi',
      'Password minimal 6 karakter': 'Password minimal 6 karakter',
      'Konfirmasi password wajib diisi': 'Konfirmasi password wajib diisi',
      'Password dan konfirmasi password tidak sama':
          'Password dan konfirmasi password tidak sama',

      // Firebase Auth errors (wrapped by NestJS)
      'auth/email-already-in-use': 'Email sudah terdaftar',
      'auth/invalid-email': 'Format email tidak valid',
      'auth/weak-password': 'Password terlalu lemah',

      // Custom backend errors (register)
      'Email sudah terdaftar': 'Email sudah terdaftar',
      'Username sudah digunakan': 'Username sudah digunakan',
      'email-already-exists': 'Email sudah terdaftar',
      'username-taken': 'Username sudah digunakan',

      // Login errors
      'Email/Username atau password salah': 'Email/Username atau password salah',
      'Identifier wajib diisi': 'Email/Username wajib diisi',
      'Akun Anda telah dinonaktifkan': 'Akun Anda telah dinonaktifkan',
    };

    // Check apakah message ada di allowed list
    for (var key in allowedErrors.keys) {
      if (message.toLowerCase().contains(key.toLowerCase())) {
        return allowedErrors[key]!;
      }
    }

    // Jika error tidak dikenali, return generic message
    return 'Terjadi kesalahan, silakan coba lagi';
  }
}
