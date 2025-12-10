import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Utility class untuk menyimpan dan mengambil token & user data
/// menggunakan FlutterSecureStorage (SECURE - Encrypted storage)
/// 
/// PENTING: Jangan gunakan SharedPreferences untuk token karena tidak aman!
/// FlutterSecureStorage menggunakan:
/// - iOS: Keychain
/// - Android: EncryptedSharedPreferences
/// - Web: Web Cryptography API
class TokenStorage {
  // Secure Storage Instance
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  // Keys untuk storage
  static const String _tokenKey = 'auth_token';
  static const String _userDataKey = 'user_data';
  static const String _userIdKey = 'user_id';
  static const String _userRoleKey = 'user_role';
  static const String _usernameKey = 'username';
  static const String _emailKey = 'email';
  static const String _profileImageUrlKey = 'profile_image_url';

  // ==================== TOKEN ====================

  /// Simpan token JWT ke secure storage
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  /// Ambil token dari secure storage
  /// Returns null jika token tidak ada
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  /// Hapus token dari secure storage
  static Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  /// Check apakah token exists
  static Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ==================== USER DATA ====================

  /// Simpan user data ke secure storage
  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    final userDataJson = jsonEncode(userData);
    await _storage.write(key: _userDataKey, value: userDataJson);
    
    // Save individual fields untuk quick access
    if (userData['uid'] != null) {
      await _storage.write(key: _userIdKey, value: userData['uid'].toString());
    }
    if (userData['role'] != null) {
      await _storage.write(key: _userRoleKey, value: userData['role'].toString());
    }
    if (userData['username'] != null) {
      await _storage.write(key: _usernameKey, value: userData['username'].toString());
    }
    if (userData['email'] != null) {
      await _storage.write(key: _emailKey, value: userData['email'].toString());
    }
    // Prioritize profileImageUrl over photoURL
    final imageUrl = userData['profileImageUrl'] ?? userData['photoURL'];
    if (imageUrl != null) {
      await _storage.write(key: _profileImageUrlKey, value: imageUrl.toString());
    }
  }

  /// Ambil user data dari secure storage
  /// Returns null jika data tidak ada
  static Future<Map<String, dynamic>?> getUserData() async {
    final userDataJson = await _storage.read(key: _userDataKey);
    
    if (userDataJson == null) return null;
    
    try {
      return jsonDecode(userDataJson) as Map<String, dynamic>;
    } catch (e) {
      // Jika error parsing, return null
      return null;
    }
  }

  /// Get user ID dari storage
  static Future<String?> getUserId() async {
    return await _storage.read(key: _userIdKey);
  }

  /// Get user role dari storage
  static Future<String?> getUserRole() async {
    return await _storage.read(key: _userRoleKey);
  }

  /// Get username dari storage
  static Future<String?> getUsername() async {
    return await _storage.read(key: _usernameKey);
  }

  /// Get email dari storage
  static Future<String?> getEmail() async {
    return await _storage.read(key: _emailKey);
  }

  /// Get profile image URL dari storage
  static Future<String?> getProfileImageUrl() async {
    return await _storage.read(key: _profileImageUrlKey);
  }

  /// Hapus user data dari secure storage
  static Future<void> deleteUserData() async {
    await _storage.delete(key: _userDataKey);
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _userRoleKey);
    await _storage.delete(key: _usernameKey);
    await _storage.delete(key: _emailKey);
    await _storage.delete(key: _profileImageUrlKey);
  }

  // ==================== CLEAR ALL ====================

  /// Clear semua data (token + user data)
  /// Digunakan saat logout
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  // ==================== CHECK AUTH ====================

  /// Check apakah user authenticated (ada token)
  static Future<bool> isAuthenticated() async {
    return await hasToken();
  }
}
