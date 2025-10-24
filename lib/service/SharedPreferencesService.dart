import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesService {
  static const String _tokenKey = "auth_token";
  static const String _userKey = "user_data";

  /// Simpan token JWT
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// Ambil token JWT
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Hapus token
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  /// Simpan data user (Map -> JSON)
  static Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    if (user['unit'] != null) {
      await prefs.setString('unit', jsonEncode(user['unit']));
      print("📦 Unit disimpan ke SharedPreferences: ${user['unit']}");
    }
    final jsonStr = jsonEncode(user);
    await prefs.setString(_userKey, jsonStr);
    print("✅ User disimpan ke SharedPreferences: $jsonStr");
  }

  /// Ambil data user (JSON -> Map)
  static Future<Map<String, dynamic>> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_userKey);
    if (jsonStr == null) return {};
    try {
      final decoded = jsonDecode(jsonStr);
      print("📥 User diambil dari SharedPreferences: $decoded");
      return decoded;
    } catch (e) {
      print("❌ Gagal decode user: $e");
      return {};
    }
  }

  /// Ambil nama user
  static Future<String?> getUserName() async {
    final user = await getUser();
    return user['NamaPengguna'];
  }

  /// Ambil menus user
  static Future<Map<String, bool>> getUserMenus() async {
    final user = await getUser();
    if (user['menus'] == null) return {};
    return Map<String, bool>.from(user['menus']);
  }

  static Future<void> saveUnit(Map<String, dynamic> unit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('unit', jsonEncode(unit));
  }

  static Future<Map<String, dynamic>?> getUnit() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('unit');
    if (jsonStr == null) return null;
    return jsonDecode(jsonStr);
  }

  /// Hapus data user
  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  /// Clear semua (logout total)
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
