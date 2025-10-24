// lib/service/SyncManager.dart
import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;

import '../models/PekerjaanPelaksanaanModelHive.dart';
import '../models/PekerjaanPelaksanaanPhotoHive.dart';

class SyncManager {
  static const String baseUrl = "http://10.96.100.119/pln";

  static const String pekerjaanBoxName = "pekerjaan_pelaksanaan";
  static const String photoBoxName = "pekerjaan_pelaksanaan_sambungan_aliran";

  /// ===========================
  /// INSERT DATA KE HIVE (Offline)
  /// ===========================
  static Future<void> insertPekerjaan(PekerjaanPelaksanaanModelHive p) async {
    final box = await Hive.openBox<PekerjaanPelaksanaanModelHive>(
      pekerjaanBoxName,
    );
    await box.add(p);
    print('📥 Pekerjaan disimpan ke Hive (offline), id=${p.localId}');
  }

  static Future<void> insertPhoto(PekerjaanPelaksanaanPhotoHive f) async {
    final box = await Hive.openBox<PekerjaanPelaksanaanPhotoHive>(photoBoxName);
    await box.add(f);
    print('📥 Foto disimpan ke Hive (offline), idPel=${f.idPelaksanaan}');
  }

  /// ===========================
  /// SYNC DATA HIVE → SERVER
  /// ===========================
  static Future<void> syncNow({String? jwtToken}) async {
    print("📡 [SYNC MANAGER] Start syncNow()");
    await _syncFromHive(jwtToken: jwtToken);
    print("✅ [SYNC MANAGER] syncNow() finished.");
  }

  static Future<void> _syncFromHive({String? jwtToken}) async {
    try {
      // pastikan box terbuka
      if (!Hive.isBoxOpen(pekerjaanBoxName)) {
        await Hive.openBox<PekerjaanPelaksanaanModelHive>(pekerjaanBoxName);
      }
      if (!Hive.isBoxOpen(photoBoxName)) {
        await Hive.openBox<PekerjaanPelaksanaanPhotoHive>(photoBoxName);
      }

      final pekerjaanBox = Hive.box<PekerjaanPelaksanaanModelHive>(
        pekerjaanBoxName,
      );
      final photoBox = Hive.box<PekerjaanPelaksanaanPhotoHive>(photoBoxName);

      // ambil semua data yang belum sync
      final pekerjaanToSync = pekerjaanBox.values
          .where((p) => (p.statusSync).toUpperCase() != 'SUDAH SYNC')
          .toList();
      final photoToSync = photoBox.values
          .where((f) => f.isSynced != true)
          .toList();

      if (pekerjaanToSync.isEmpty && photoToSync.isEmpty) {
        print("⚠️ [HIVE] Tidak ada item BELUM SYNC.");
        return;
      }

      final headers = {
        "Content-Type": "application/json",
        if (jwtToken != null && jwtToken.isNotEmpty)
          "Authorization": "Bearer $jwtToken",
      };

      // =====================
      // KIRIM DATA PEKERJAAN
      // =====================
      for (var p in pekerjaanToSync) {
        try {
          final payload = {"IdPelaksanaan": p.localId, ...p.toJson()};

          print("📤 [UPLOAD] Kirim pekerjaan ${p.localId} ke server...");
          final res = await http.post(
            Uri.parse("$baseUrl/input_monitoring_target.php"),
            headers: headers,
            body: jsonEncode(payload),
          );

          print("📨 [RESPON] pekerjaan ${p.localId} => ${res.statusCode}");

          if (res.statusCode == 200) {
            final body = jsonDecode(res.body);
            if (body['success'] == true) {
              p.statusSync = "SUDAH SYNC";
              await p.save();
              print("✅ [SYNC OK] pekerjaan ${p.localId} ditandai SUDAH SYNC");
            } else {
              print("⚠️ [SYNC GAGAL] ${body['error'] ?? 'Server error'}");
            }
          } else {
            print("💥 [HTTP ERROR] status ${res.statusCode} body=${res.body}");
          }
        } catch (e) {
          print("💥 [HIVE] Error kirim pekerjaan ${p.localId}: $e");
        }
      }

      // =====================
      // KIRIM FOTO
      // =====================
      for (var f in photoToSync) {
        try {
          final payload = f.toJson();

          print("📤 [UPLOAD] Kirim foto ${f.idPelaksanaan} ke server...");
          final res = await http.post(
            Uri.parse("$baseUrl/pekerjaan_pelaksanaan_sambungan_aliran.php"),
            headers: headers,
            body: jsonEncode(payload),
          );

          print("📨 [RESPON] foto ${f.idPelaksanaan} => ${res.statusCode}");

          if (res.statusCode == 200) {
            final body = jsonDecode(res.body);
            if (body['success'] == true) {
              f.isSynced = true;
              await f.save();
              print("✅ [SYNC OK] foto ${f.idPelaksanaan} ditandai synced");
            } else {
              print("⚠️ [SYNC GAGAL] ${body['error'] ?? 'Server error'}");
            }
          } else {
            print("💥 [HTTP ERROR] status ${res.statusCode} body=${res.body}");
          }
        } catch (e) {
          print("💥 [HIVE] Error kirim foto ${f.idPelaksanaan}: $e");
        }
      }
    } catch (e, st) {
      print("💥 [SYNC ERROR] Terjadi kesalahan besar: $e");
      print(st);
    }
  }
}
