import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'package:wifi_iot/wifi_iot.dart';

import 'splash_screen.dart';
import 'service/SyncManager.dart';
import 'models/PekerjaanPelaksanaanModelHive.dart';
import 'models/PekerjaanPelaksanaanPhotoHive.dart';
import 'models/MonitoringTargetModelHive.dart';
import 'service/SharedPreferencesService.dart';

// 🔹 Global key buat SnackBar
final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: "assets/.env");

  // ✅ Inisialisasi Hive
  await Hive.initFlutter();
  Hive.registerAdapter(PekerjaanPelaksanaanModelHiveAdapter());
  Hive.registerAdapter(PekerjaanPelaksanaanPhotoHiveAdapter());
  Hive.registerAdapter(MonitoringTargetModelHiveAdapter());

  // ✅ Buka box yang dibutuhkan
  await Hive.openBox<PekerjaanPelaksanaanModelHive>('pekerjaan_pelaksanaan');
  await Hive.openBox<PekerjaanPelaksanaanPhotoHive>(
    'pekerjaan_pelaksanaan_sambungan_aliran',
  );
  await Hive.openBox<MonitoringTargetModelHive>('monitoring_target');

  runApp(const MyApp());

  // 🔄 Jalankan sync awal di background
  try {
    final token = await SharedPreferencesService.getToken() ?? '';
    await SyncManager.syncNow(jwtToken: token);
    _showSnackBar("🔁 AutoSyncService aktif di background");
    print("✅ SyncManager.syncNow() berhasil dijalankan di background");
  } catch (e, st) {
    _showSnackBar("⚠️ AutoSyncService error: $e");
    print("🚨 Error saat menjalankan AutoSyncService: $e\n$st");
  }

  // 🔍 Listener perubahan koneksi
  Connectivity().onConnectivityChanged.listen((result) async {
    try {
      if (result == ConnectivityResult.none) {
        _showSnackBar("❌ Tidak ada koneksi internet");
        print("🌐 Status: Offline");
        return;
      }

      // Pastikan izin lokasi sudah aktif
      await _requestLocationPermission();

      bool isWifiKantor = await _cekSSIDKantor();
      bool isIPKantor = await _cekIPKantor();
      bool isServerKantor = await _cekServerKantor();

      print(
        "🔎 Hasil deteksi jaringan → "
        "SSID=$isWifiKantor | IP=$isIPKantor | Server=$isServerKantor",
      );

      if (isWifiKantor || isIPKantor || isServerKantor) {
        _showSnackBar("🏢 Terhubung ke jaringan kantor — sync dimulai...");
        final token = await SharedPreferencesService.getToken() ?? '';
        await SyncManager.syncNow(jwtToken: token);
        print("✅ Sync otomatis selesai tanpa error");
      } else {
        _showSnackBar("🌐 Bukan jaringan kantor, auto-sync dijeda");
        print("🕓 Sync dijeda karena bukan jaringan kantor");
      }
    } catch (e, st) {
      _showSnackBar("⚠️ Error saat auto-sync: $e");
      print("🚨 Error saat auto-sync listener: $e\n$st");
    }
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: messengerKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const SplashScreen(),
    );
  }
}

// 🔔 SnackBar helper
void _showSnackBar(String message) {
  messengerKey.currentState?.showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 3),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

// 📍 Permission lokasi
Future<void> _requestLocationPermission() async {
  var status = await Permission.location.status;
  if (!status.isGranted) {
    await Permission.location.request();
  }
}

// 📶 Cek SSID kantor
Future<bool> _cekSSIDKantor() async {
  try {
    final wifiName = await WiFiForIoTPlugin.getSSID();
    print("📶 SSID aktif: $wifiName");
    if (wifiName == null || wifiName == "<unknown ssid>") return false;
    if (wifiName.toUpperCase().contains("CIKOKOL")) {
      print("✅ Terdeteksi jaringan kantor ($wifiName)");
      return true;
    }
  } catch (e) {
    print("⚠️ Error cek SSID: $e");
  }
  return false;
}

// 🌐 Cek IP kantor
Future<bool> _cekIPKantor() async {
  try {
    final interfaces = await NetworkInterface.list();
    for (var interface in interfaces) {
      for (var addr in interface.addresses) {
        if (addr.address.startsWith('10.96.100.')) {
          print("💻 IP kantor terdeteksi: ${addr.address}");
          return true;
        }
      }
    }
  } catch (e) {
    print("⚠️ Error cek IP: $e");
  }
  return false;
}

// 🖥️ Cek koneksi ke server kantor
Future<bool> _cekServerKantor() async {
  try {
    final response = await http
        .get(Uri.parse("http://10.96.100.119/pln"))
        .timeout(const Duration(seconds: 3));

    if (response.statusCode == 200) {
      print("✅ Server kantor aktif (HTTP 200)");
      return true;
    } else {
      print("⚠️ Server balas kode: ${response.statusCode}");
    }
  } on TimeoutException catch (e) {
    print("⏰ Timeout saat koneksi ke server kantor: $e");
  } on SocketException catch (e) {
    print("🚫 Tidak bisa konek ke server kantor: $e");
  } catch (e) {
    print("⚠️ Error umum saat cek server: $e");
  }
  return false;
}
