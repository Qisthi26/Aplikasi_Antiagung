// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_pln/models/MonitoringTargetModelHive.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:wifi_iot/wifi_iot.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../service/SharedPreferencesService.dart';
import 'InputMonitoringTarget.dart';
import '../../models/DataMasterMonitoringTarget.dart';

class MonitoringTarget extends StatefulWidget {
  const MonitoringTarget({super.key});

  @override
  State<MonitoringTarget> createState() => _MonitoringTargetState();
}

class _MonitoringTargetState extends State<MonitoringTarget> {
  Box<MonitoringTargetModelHive>? targetBox;
  Box? _cache;
  List<Map<String, dynamic>> _pelanggan = [];
  bool _isLoading = true;
  String _search = '';
  final String _sort = 'namaAsc';
  Timer? _debounce;

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  final String baseUrl = "http://10.96.100.119/pln";

  @override
  void initState() {
    super.initState();
    _initHiveAndFetch();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _initHiveAndFetch() async {
    if (!Hive.isBoxOpen('monitoring_target')) {
      await Hive.openBox<MonitoringTargetModelHive>('monitoring_target');
    }
    if (!Hive.isBoxOpen('cache')) await Hive.openBox('cache');

    targetBox = Hive.box<MonitoringTargetModelHive>('monitoring_target');
    _cache = Hive.box('cache');

    _fetchPelanggan();
  }

  Future<bool> _isKoneksiKantor() async {
    try {
      var status = await Permission.location.request();
      if (!status.isGranted) return false;

      final ssid = await WiFiForIoTPlugin.getSSID();
      if (ssid != null && ssid.toUpperCase().contains("CIKOKOL")) {
        return true;
      }
    } catch (e) {
      print("⚠️ Gagal deteksi SSID: $e");
    }
    return false;
  }

  Future<void> _fetchPelanggan() async {
    setState(() => _isLoading = true);
    try {
      final hasKoneksiKantor = await _isKoneksiKantor();
      bool canReachServer = false;

      if (hasKoneksiKantor) {
        try {
          final pingRes = await http
              .get(Uri.parse("$baseUrl/ping.php"))
              .timeout(const Duration(seconds: 5));
          if (pingRes.statusCode == 200) canReachServer = true;
        } catch (_) {
          canReachServer = false;
        }
      }

      if (hasKoneksiKantor && canReachServer) {
        final token = await SharedPreferencesService.getToken();
        final response = await http
            .get(
              Uri.parse(
                "$baseUrl/monitoring_target.php?search=$_search&sort=$_sort",
              ),
              headers: {
                "Authorization": "Bearer $token",
                "Content-Type": "application/json",
              },
            )
            .timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          final decoded = jsonDecode(response.body);
          List<dynamic> dataList;

          if (decoded is Map && decoded['data'] is List) {
            dataList = decoded['data'];
          } else if (decoded is List) {
            dataList = decoded;
          } else {
            _showSnack("Format data tidak sesuai", isError: true);
            _loadCache();
            return;
          }

          await targetBox!.clear();
          final List<Map<String, dynamic>> uiList = [];

          for (var item in dataList) {
            final master = DataMaster.fromJson(item);
            final hiveModel = MonitoringTargetModelHive(
              idPel: master.idPel,
              nama: master.nama,
              alamat: master.alamat,
              tagihan: master.tagihan,
              indexOrder: master.indexOrder,
              tikorLatDil: master.tikorLatDil ?? 0.0,
              tikorLongDil: master.tikorLongDil ?? 0.0,
              tikorLatBongkar: master.tikorLatBongkar ?? 0.0,
              tikorLongBongkar: master.tikorLongBongkar ?? 0.0,
              namaPekerjaan: master.namaPekerjaan,
              isSynced: true,
            );
            await targetBox!.put(master.idPel, hiveModel);

            uiList.add({
              'id': master.idPel,
              'nama': master.nama,
              'alamat': master.alamat,
              'tagihan': _currencyFormat.format(master.tagihan),
              'indexOrder': master.indexOrder,
              'tikorLatDil': master.tikorLatDil ?? 0.0,
              'tikorLongDil': master.tikorLongDil ?? 0.0,
              'tikorLatBongkar': master.tikorLatBongkar ?? 0.0,
              'tikorLongBongkar': master.tikorLongBongkar ?? 0.0,
              'namaPekerjaan': master.namaPekerjaan,
            });
          }

          _cache?.put('pelanggan', uiList);
          setState(() => _pelanggan = uiList);
          _showSnack("📶 Data diambil dari server (WiFi kantor)");
        } else {
          _showSnack(
            "Gagal ambil data (${response.statusCode})",
            isError: true,
          );
          _loadCache();
        }
      } else {
        _showSnack("📴 Mode offline (data dari cache)");
        _loadCache();
      }
    } catch (e) {
      _showSnack("Offline mode: ${e.toString()}", isError: true);
      _loadCache();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _loadCache() {
    final cached = _cache?.get('pelanggan', defaultValue: []);
    if (cached is List) {
      setState(() {
        _pelanggan = cached
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      });
    } else {
      setState(() => _pelanggan = []);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.blueAccent,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<String?> getNamaAkunEksekusi() async {
    final token = await SharedPreferencesService.getToken();
    if (token == null) return null;
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(token.split('.')[1])),
      );
      final payloadMap = json.decode(payload);
      return payloadMap['username']?.toString() ??
          payloadMap['email']?.toString();
    } catch (_) {
      return null;
    }
  }

  void _goToInputForm(Map<dynamic, dynamic> pelanggan) async {
    final namaAkunEksekusi = await getNamaAkunEksekusi();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InputMonitoringTarget(
          idPel: pelanggan['id']?.toString() ?? '',
          nama: pelanggan['nama']?.toString() ?? '',
          tagihan: pelanggan['tagihan']?.toString() ?? 'Rp 0',
          indexOrder: pelanggan['indexOrder']?.toString() ?? '',
          alamat: pelanggan['alamat']?.toString() ?? '',
          namaAkunEksekusi: namaAkunEksekusi ?? 'unknown',
          tikorLatDil: (pelanggan['tikorLatDil'] ?? 0.0) as double,
          tikorLongDil: (pelanggan['tikorLongDil'] ?? 0.0) as double,
          tikorLatBongkar: (pelanggan['tikorLatBongkar'] ?? 0.0) as double,
          tikorLongBongkar: (pelanggan['tikorLongBongkar'] ?? 0.0) as double,
          namaPekerjaan: (pelanggan['namaPekerjaan'] ?? '').toString(),
        ),
      ),
    );
    _fetchPelanggan();
  }

  void _onSearchChanged(String val) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() => _search = val);
      _fetchPelanggan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // background dekorasi kuning
          Positioned(
            left: -115,
            top: -220,
            child: Transform.rotate(
              angle: 337.99 * 3.1415 / 180,
              child: Container(
                width: 482,
                height: 482,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFFEFE62F), Colors.white],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                children: [
                  // header
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F1F1),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.25),
                                offset: const Offset(0, 3),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        "Monitoring Target",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 40),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Search bar
                  Container(
                    height: 45,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFF14A2BA)),
                      borderRadius: BorderRadius.circular(7),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.25),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search, color: Colors.black38),
                        hintText: "Cari ID pelanggan...",
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: Colors.black38),
                      ),
                      onChanged: _onSearchChanged,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Expanded(
                    child: _isLoading
                        ? ListView.builder(
                            itemCount: 6,
                            itemBuilder: (_, __) => Shimmer.fromColors(
                              baseColor: Colors.grey.shade300,
                              highlightColor: Colors.grey.shade100,
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                height: 115,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          )
                        : _pelanggan.isEmpty
                        ? const Center(
                            child: Text("Tidak ada pelanggan ditemukan"),
                          )
                        : RefreshIndicator(
                            onRefresh: _fetchPelanggan,
                            child: ListView.builder(
                              itemCount: _pelanggan.length,
                              itemBuilder: (context, i) {
                                final p = _pelanggan[i];
                                return CustomerCardWidget(
                                  customerId: p['id'] ?? '-',
                                  customerName: p['nama'] ?? '(Tanpa Nama)',
                                  amount: p['tagihan'] ?? 'Rp 0',
                                  status: p['namaPekerjaan'] ?? '',
                                  onTap: () => _goToInputForm(p),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomerCardWidget extends StatelessWidget {
  final String customerId;
  final String customerName;
  final String amount;
  final String status;
  final VoidCallback onTap;

  const CustomerCardWidget({
    super.key,
    required this.customerId,
    required this.customerName,
    required this.amount,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        height: 136,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              offset: Offset(0, 4),
              blurRadius: 4,
            ),
          ],
        ),
        child: Stack(
          children: [
            // atas gradasi
            Container(
              height: 98,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF14A0B7), Color(0xFF138097)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
              ),
            ),
            // petir
            const Positioned(
              left: -20,
              top: -15,
              child: Icon(
                Icons.flash_on_rounded,
                color: Colors.yellow,
                size: 150,
              ),
            ),
            // user icon
            const Positioned(
              left: 15,
              top: 15,
              child: Icon(
                Icons.person_rounded,
                color: Color(0xFF125D72),
                size: 70,
              ),
            ),
            // bawah abu
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 38,
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFEAEAEA),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(10),
                  ),
                ),
              ),
            ),
            // info text
            Positioned(
              left: 130,
              top: 15,
              right: 50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    customerId,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    customerName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFDD0),
                      border: Border.all(color: Color(0xFFFFE101), width: 1.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: const TextStyle(
                        color: Color(0xFFB4A113),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Positioned(
              right: 20,
              top: 50,
              child: Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
                size: 16,
              ),
            ),
            Positioned(
              left: 27,
              bottom: 8,
              child: Text(
                "Tagihan : $amount",
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
