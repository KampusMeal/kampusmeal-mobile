import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Utility class untuk menyimpan dan mengambil token & user data
/// menggunakan SharedPreferences (local storage)
class TokenStorage {
  // Keys untuk storage
  static const String _tokenKey = 'auth_token';
  static const String _userDataKey = 'user_data';

  /// Simpan token JWT ke local storage
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// Ambil token dari local storage
  /// Returns null jika token tidak ada
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Hapus token dari local storage
  static Future<void> deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  /// Check apakah token exists
  static Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Simpan user data ke local storage
  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    final userDataJson = jsonEncode(userData);
    await prefs.setString(_userDataKey, userDataJson);
  }

  /// Ambil user data dari local storage
  /// Returns null jika data tidak ada
  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userDataJson = prefs.getString(_userDataKey);
    
    if (userDataJson == null) return null;
    
    try {
      return jsonDecode(userDataJson) as Map<String, dynamic>;
    } catch (e) {
      // Jika error parsing, return null
      return null;
    }
  }

  /// Hapus user data dari local storage
  static Future<void> deleteUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userDataKey);
  }

  /// Clear semua data (token + user data)
  /// Digunakan saat logout
  static Future<void> clearAll() async {
    await deleteToken();
    await deleteUserData();
  }
}
