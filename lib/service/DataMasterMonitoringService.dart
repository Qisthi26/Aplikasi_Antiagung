import 'dart:convert';
import 'package:http/http.dart' as http;

import 'JwtService.dart';
import 'SharedPreferencesService.dart';

class DataMasterMonitoringService {
  final String baseUrl;

  DataMasterMonitoringService(this.baseUrl);

  /// Ambil data master monitoring dari server
  Future<List<dynamic>> getDataMaster(String endpoint) async {
    try {
      final token = await SharedPreferencesService.getToken();
      if (token == null || JwtService.isTokenExpired(token)) {
        print("❌ Token tidak valid atau sudah expired");
        return [];
      }

      final response = await http.get(
        Uri.parse('$baseUrl/$endpoint'),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("❌ Gagal ambil data master: ${response.body}");
        return [];
      }
    } catch (e) {
      print("⚠️ Error getDataMaster: $e");
      return [];
    }
  }
}
