import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../service/JwtService.dart';
import '../service/SharedPreferencesService.dart';

class NotifPage extends StatefulWidget {
  const NotifPage({super.key});

  @override
  State<NotifPage> createState() => _NotifPageState();
}

class _NotifPageState extends State<NotifPage> {
  List<dynamic> notifications = [];
  bool isExpired = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    final token = await SharedPreferencesService.getToken();
    if (token == null || JwtService.isTokenExpired(token)) {
      setState(() {
        isExpired = true;
        isLoading = false;
      });
      return;
    }

    try {
      // Ganti endpoint sesuai API server kamu
      final response = await http.get(
        Uri.parse("http://10.96.100.119/pln/notifications"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        setState(() {
          notifications = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        setState(() {
          notifications = [];
          isLoading = false;
        });
        print("❌ Gagal ambil notifikasi: ${response.body}");
      }
    } catch (e) {
      setState(() {
        notifications = [];
        isLoading = false;
      });
      print("⚠️ Error ambil notifikasi: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notifikasi")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : isExpired
          ? const Center(child: Text("⚠️ Token expired, silakan login ulang"))
          : notifications.isEmpty
          ? const Center(child: Text("Tidak ada notifikasi"))
          : ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notif = notifications[index];
                return ListTile(
                  leading: const Icon(Icons.notifications),
                  title: Text(notif['title'] ?? "Notifikasi"),
                  subtitle: Text(notif['message'] ?? "-"),
                );
              },
            ),
    );
  }
}
