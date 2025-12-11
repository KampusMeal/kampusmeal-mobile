import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../models/user.dart';
import 'api_client.dart';

class UserService {
  final ApiClient _apiClient = ApiClient();

  /// Get current user profile
  Future<UserModel> getProfile() async {
    try {
      final response = await _apiClient.dio.get('/auth/me');

      if (response.statusCode == 200) {
        final profileResponse = ProfileResponse.fromJson(
          response.data as Map<String, dynamic>,
        );
        if (profileResponse.data != null) {
          return profileResponse.data!;
        }
        throw Exception('Data profile tidak ditemukan');
      } else {
        throw Exception('Gagal mengambil profile');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Update user address
  Future<UserModel> updateAddress({
    required String namaAlamat,
    required String detilAlamat,
  }) async {
    try {
      final response = await _apiClient.dio.patch(
        '/auth/address',
        data: {
          'namaAlamat': namaAlamat,
          'detilAlamat': detilAlamat,
        },
      );

      if (response.statusCode == 200) {
        final updateResponse = UpdateProfileResponse.fromJson(
          response.data as Map<String, dynamic>,
        );
        if (updateResponse.data != null) {
          return updateResponse.data!;
        }
        throw Exception('Data user tidak ditemukan');
      } else {
        throw Exception('Gagal memperbarui alamat');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Update user profile
  /// All parameters are optional, but at least one must be provided
  Future<UserModel> updateProfile({
    String? username,
    Uint8List? profileImageBytes,
    String? profileImageName,
    String? oldPassword,
    String? newPassword,
    String? confirmPassword,
  }) async {
    try {
      final Map<String, dynamic> formDataMap = {};

      // Add username if provided
      if (username != null && username.isNotEmpty) {
        formDataMap['username'] = username;
      }

      // Add profile image if provided
      if (profileImageBytes != null && profileImageName != null) {
        formDataMap['profileImage'] = MultipartFile.fromBytes(
          profileImageBytes,
          filename: profileImageName,
        );
      }

      // Add password fields if all provided
      if (oldPassword != null && oldPassword.isNotEmpty) {
        formDataMap['oldPassword'] = oldPassword;
      }
      if (newPassword != null && newPassword.isNotEmpty) {
        formDataMap['newPassword'] = newPassword;
      }
      if (confirmPassword != null && confirmPassword.isNotEmpty) {
        formDataMap['confirmPassword'] = confirmPassword;
      }

      // Check if at least one field is provided
      if (formDataMap.isEmpty) {
        throw Exception('Minimal satu perubahan harus dilakukan');
      }

      final formData = FormData.fromMap(formDataMap);

      final response = await _apiClient.dio.patch(
        '/auth/profile',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );

      if (response.statusCode == 200) {
        final updateResponse = UpdateProfileResponse.fromJson(
          response.data as Map<String, dynamic>,
        );
        if (updateResponse.data != null) {
          return updateResponse.data!;
        }
        throw Exception('Data user tidak ditemukan');
      } else {
        throw Exception('Gagal memperbarui profil');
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
        // Handle validation errors
        if (data is Map<String, dynamic>) {
          if (data['errors'] != null && data['errors'] is List) {
            final errors = data['errors'] as List;
            if (errors.isNotEmpty) {
              final firstError = errors[0];
              if (firstError is Map<String, dynamic>) {
                return Exception(firstError['message'] ?? 'Data tidak valid');
              }
            }
          }
          return Exception(data['message'] ?? 'Data tidak valid');
        }
        return Exception('Data tidak valid');
      }

      if (statusCode != null && statusCode >= 400 && statusCode < 500) {
        final message = data is Map<String, dynamic>
            ? data['message'] ?? 'Gagal memperbarui profil'
            : 'Gagal memperbarui profil';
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
