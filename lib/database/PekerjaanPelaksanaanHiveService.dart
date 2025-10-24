import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../models/PekerjaanPelaksanaanModelHive.dart';

class PekerjaanPelaksanaanHiveService {
  static const String boxName = "pekerjaan_pelaksanaan";

  Future<Box<PekerjaanPelaksanaanModelHive>> _openBox() async {
    return await Hive.openBox<PekerjaanPelaksanaanModelHive>(boxName);
  }

  // Tambah data ke lokal Hive
  Future<void> addPekerjaan(PekerjaanPelaksanaanModelHive data) async {
    final box = await _openBox();
    await box.add(data);
  }

  // Ambil semua data lokal
  Future<List<PekerjaanPelaksanaanModelHive>> getAllPekerjaan() async {
    final box = await _openBox();
    return box.values.toList();
  }

  // ✅ Ambil data dari server MySQL ke lokal Hive
  Future<void> syncFromServer(String apiUrl) async {
    try {
      var response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final box = await _openBox();
        List<dynamic> data = jsonDecode(response.body);

        await box.clear(); // bersihkan dulu biar data up-to-date
        for (var item in data) {
          box.add(PekerjaanPelaksanaanModelHive.fromJson(item));
        }
      }
    } catch (e) {
      print("⚠️ Error fetch from server: $e");
    }
  }

  // ✅ Sinkronisasi ke server MySQL
  Future<void> syncToServer(String apiUrl) async {
    final box = await _openBox();
    for (var pekerjaan in box.values) {
      try {
        var response = await http.post(
          Uri.parse(apiUrl),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(pekerjaan.toJson()),
        );
        if (response.statusCode != 200) {
          print(
            "❌ Gagal sync data dengan IdPel: ${pekerjaan.idPel}, Status: ${response.statusCode}",
          );
        }
      } catch (e) {
        print("⚠️ Error sync: $e");
      }
    }
  }
}
