import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_pln/pages/dashboard.dart';
import 'daftar.dart';
import 'package:flutter_pln/service/SharedPreferencesService.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscureText = true;
  bool _isLoading = false;

  final _namaAkunEksekusi = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final String baseUrl = "http://10.96.100.119/pln";

  void _togglePasswordVisibility() =>
      setState(() => _obscureText = !_obscureText);

  // === LOGIN LOGIC ===
  Future<void> loginUser() async {
    if (_isLoading) return;

    if (_namaAkunEksekusi.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      _showSnack('Isi semua field dulu.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "namaAkunEksekusi": _namaAkunEksekusi.text.trim(),
          "alamatEmailEksekusi": _emailController.text.trim(),
          "kataKunciEksekusi": _passwordController.text,
        }),
      );

      print("🟡 Status: ${response.statusCode}");
      print("🟢 Body: ${response.body}");

      if (response.statusCode != 200) {
        return _showErrorDialog(
          "Error: ${response.statusCode}. Gagal hubungi server.",
        );
      }

      if (response.body.isEmpty) {
        return _showErrorDialog("Respons kosong dari server.");
      }

      final data = jsonDecode(response.body);
      final bool success = data['success'] == true;

      if (!success) {
        return _showErrorDialog(data['message'] ?? "Login gagal, coba lagi!");
      }

      // ✅ Simpan token & data user
      final token = data['token']?.toString() ?? '';
      final menus = Map<String, bool>.from(data['menus'] ?? {});

      await SharedPreferencesService.saveToken(token);

      // Decode payload JWT untuk ambil nama & email
      String? nama;
      String? email;
      try {
        final parts = token.split('.');
        if (parts.length == 3) {
          final payload = json.decode(
            utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
          );
          nama = payload['nama'];
          email = payload['email'];
        }
      } catch (e) {
        print("⚠️ Gagal decode JWT payload: $e");
      }

      // Simpan user data lengkap
      await SharedPreferencesService.saveUser({
        "NamaPengguna": nama ?? _namaAkunEksekusi.text.trim(),
        "Email": email ?? _emailController.text.trim(),
        "menus": menus,
        "unit": data['unit'] ?? {},
        "pekerjaan": data['pekerjaan'] ?? [],
      });

      // 🔹 Tambahkan baris ini supaya unit juga tersimpan terpisah:
      await SharedPreferencesService.saveUnit(data['unit'] ?? {});

      print("✅ Login sukses, pindah ke dashboard...");

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } catch (e) {
      _showErrorDialog("Kesalahan jaringan: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF215E6E),
        content: Text(message, style: const TextStyle(color: Colors.white)),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Login Gagal"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withOpacity(0.9),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  void dispose() {
    _namaAkunEksekusi.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseTheme = Theme.of(context);
    final Color brand = const Color.fromRGBO(18, 93, 114, 1);

    final theme = baseTheme.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: brand,
        brightness: Brightness.light,
      ),
      primaryColor: brand,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: brand,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          minimumSize: const Size(double.infinity, 52),
        ),
      ),
    );

    return Theme(
      data: theme,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned(
              right: -100,
              bottom: -106.81,
              child: Transform.rotate(
                angle: 154.772 * 3.14159 / 180,
                child: CustomPaint(
                  size: const Size(556.168, 359.624),
                  painter: EllipsePainter(),
                ),
              ),
            ),
            Positioned(
              left: -137.73,
              top: -209.73,
              child: CustomPaint(
                size: const Size(474, 474),
                painter: CirclePainter(),
              ),
            ),
            Container(color: Colors.black.withOpacity(0.05)),

            Center(
              child: Container(
                width: 350,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(160, 255, 255, 255),
                  border: Border.all(color: Colors.white, width: 2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Masuk',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 30),
                    TextField(
                      controller: _namaAkunEksekusi,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        label: "Nama Akun Eksekusi",
                        icon: Icons.account_circle_outlined,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        label: "Alamat Email",
                        icon: Icons.email_outlined,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscureText,
                      decoration: _inputDecoration(
                        label: "Kata Kunci",
                        icon: Icons.lock_outline,
                        suffix: IconButton(
                          onPressed: _togglePasswordVisibility,
                          icon: Icon(
                            _obscureText
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: _isLoading
                          ? const Center(
                              key: ValueKey('loading'),
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 6),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : ElevatedButton(
                              key: const ValueKey('button'),
                              onPressed: loginUser,
                              child: const Text("Masuk"),
                            ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Belum punya akun?',
                          style: TextStyle(color: Colors.black87),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RegisterPage(),
                              ),
                            );
                          },
                          child: const Text('Daftar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EllipsePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFEFE62F), Color.fromARGB(0, 255, 255, 255)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawOval(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFEFE62F), Color.fromARGB(0, 255, 255, 255)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width / 2,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
