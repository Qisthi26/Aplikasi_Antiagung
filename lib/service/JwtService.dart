import 'dart:convert';

class JwtService {
  /// Decode JWT tanpa validasi signature
  static Map<String, dynamic>? decodeToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        throw Exception('Token tidak valid');
      }

      final payload = _decodeBase64(parts[1]);
      final payloadMap = jsonDecode(payload);
      return payloadMap;
    } catch (e) {
      print("❌ Error decode token: $e");
      return null;
    }
  }

  /// Cek apakah token sudah expired
  static bool isTokenExpired(String token) {
    final payload = decodeToken(token);
    if (payload == null) return true;

    if (!payload.containsKey('exp')) {
      print(
        "⚠️ Token tidak memiliki field 'exp' — dianggap valid (non-expiring)",
      );
      return false; // ubah di sini
    }

    final exp = payload['exp'];
    final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
    return DateTime.now().isAfter(expiryDate);
  }

  /// Helper decode base64
  static String _decodeBase64(String str) {
    String output = str.replaceAll('-', '+').replaceAll('_', '/');
    switch (output.length % 4) {
      case 0:
        break;
      case 2:
        output += '==';
        break;
      case 3:
        output += '=';
        break;
      default:
        throw Exception('Format base64 tidak valid');
    }
    return utf8.decode(base64Url.decode(output));
  }
}
