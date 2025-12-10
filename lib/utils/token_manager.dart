import 'dart:convert';
import 'token_storage.dart';

/// Utility class untuk manage dan validate JWT tokens dari Firebase
class TokenManager {
  /// Decode JWT token dan ambil payload
  /// Returns null jika token invalid atau format salah
  static Map<String, dynamic>? decodeToken(String token) {
    try {
      // JWT format: header.payload.signature
      final parts = token.split('.');
      if (parts.length != 3) {
        return null;
      }

      // Decode payload (base64)
      final payload = parts[1];
      
      // Normalize base64 string (add padding if needed)
      var normalizedPayload = payload.replaceAll('-', '+').replaceAll('_', '/');
      switch (normalizedPayload.length % 4) {
        case 2:
          normalizedPayload += '==';
          break;
        case 3:
          normalizedPayload += '=';
          break;
      }

      // Decode from base64
      final decoded = utf8.decode(base64.decode(normalizedPayload));
      return jsonDecode(decoded) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Check apakah token sudah expired
  /// Returns true jika token expired atau invalid
  static bool isTokenExpired(String token) {
    final payload = decodeToken(token);
    if (payload == null) {
      return true; // Invalid token = expired
    }

    // Get expiration time (exp claim dalam seconds)
    final exp = payload['exp'];
    if (exp == null) {
      return true; // No expiration = treat as expired
    }

    // Compare dengan waktu sekarang
    final expirationTime = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
    final now = DateTime.now();

    return now.isAfter(expirationTime);
  }

  /// Get waktu kapan token akan expired
  /// Returns null jika token invalid
  static DateTime? getTokenExpirationTime(String token) {
    final payload = decodeToken(token);
    if (payload == null) {
      return null;
    }

    final exp = payload['exp'];
    if (exp == null) {
      return null;
    }

    return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
  }

  /// Check berapa lama lagi token akan expired (dalam menit)
  /// Returns null jika token invalid atau sudah expired
  static int? getMinutesUntilExpiration(String token) {
    final expirationTime = getTokenExpirationTime(token);
    if (expirationTime == null) {
      return null;
    }

    final now = DateTime.now();
    if (now.isAfter(expirationTime)) {
      return null; // Already expired
    }

    final difference = expirationTime.difference(now);
    return difference.inMinutes;
  }

  /// Validate token dari storage
  /// Returns:
  /// - token string jika valid
  /// - null jika token tidak ada, invalid, atau expired
  static Future<String?> getValidToken() async {
    final token = await TokenStorage.getToken();
    
    if (token == null || token.isEmpty) {
      return null;
    }

    // Check if expired
    if (isTokenExpired(token)) {
      // Token expired, clear storage
      await TokenStorage.clearAll();
      return null;
    }

    return token;
  }

  /// Check apakah user masih authenticated dengan token yang valid
  static Future<bool> isAuthenticated() async {
    final token = await getValidToken();
    return token != null;
  }

  /// Get user ID dari token
  /// Returns null jika token invalid
  static String? getUserIdFromToken(String token) {
    final payload = decodeToken(token);
    if (payload == null) {
      return null;
    }

    // Firebase token biasanya punya 'user_id' atau 'uid' claim
    return payload['user_id'] ?? payload['uid'] ?? payload['sub'];
  }

  /// Get user email dari token
  /// Returns null jika token invalid
  static String? getUserEmailFromToken(String token) {
    final payload = decodeToken(token);
    if (payload == null) {
      return null;
    }

    return payload['email'];
  }

  /// Debug function untuk print token info
  static void printTokenInfo(String token) {
    final payload = decodeToken(token);
    if (payload == null) {
      print('❌ Invalid token');
      return;
    }

    print('📝 Token Info:');
    print('   User ID: ${getUserIdFromToken(token)}');
    print('   Email: ${getUserEmailFromToken(token)}');
    
    final expirationTime = getTokenExpirationTime(token);
    if (expirationTime != null) {
      print('   Expires at: $expirationTime');
      final minutesLeft = getMinutesUntilExpiration(token);
      if (minutesLeft != null) {
        print('   Time left: $minutesLeft minutes');
      } else {
        print('   Status: ❌ EXPIRED');
      }
    }

    print('   Is expired: ${isTokenExpired(token)}');
  }
}
