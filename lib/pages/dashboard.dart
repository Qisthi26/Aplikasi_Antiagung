import 'package:flutter/material.dart';
import 'package:convex_bottom_bar/convex_bottom_bar.dart';

import 'monitoring_target/MonitoringTarget.dart';
import 'profil.dart';
import 'notif.dart';
import '../service/SharedPreferencesService.dart';
import '../login.dart';
import '../widget/model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  late User _user;
  bool _isLoading = true;
  String? namaUser;

  @override
  void initState() {
    super.initState();
    _loadUserMenus();
    _getUserName();
  }

  /// Ambil nama user
  Future<void> _getUserName() async {
    String? name = await SharedPreferencesService.getUserName();
    setState(() {
      namaUser = name;
    });
  }

  /// Ambil token & menus dari SharedPreferences
  Future<void> _loadUserMenus() async {
    String? token = await SharedPreferencesService.getToken();

    if (token == null) {
      // Kalau token ga ada → balik ke login
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
      return;
    }

    Map<String, bool> menus = await SharedPreferencesService.getUserMenus();

    _user = User(token: token, menus: menus);

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final pages = [
      HomeContent(user: _user),
      const NotifPage(),
      const ProfilPage(),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: ConvexAppBar(
        style: TabStyle.reactCircle,
        items: const [
          TabItem(icon: Icons.home, title: 'Beranda'),
          TabItem(icon: Icons.notifications, title: 'Notif'),
          TabItem(icon: Icons.person, title: 'Profil'),
        ],
        initialActiveIndex: _selectedIndex,
        onTap: (int i) {
          setState(() {
            _selectedIndex = i;
          });
        },
        backgroundColor: const Color(0xFF14A2BA),
        activeColor: Colors.white,
      ),
    );
  }
}

class HomeContent extends StatelessWidget {
  final User user;
  HomeContent({super.key, required this.user});

  final Map<String, Widget> pageMappings = {
    "Monitoring Target": const MonitoringTarget(),
    "Cek Pasang Baru": const NotifPage(),
    "Penagihan Piutang Pajar": const ProfilPage(),
    "Penagihan Pasca Bayar": const ProfilPage(),
    "Penagihan Prabayar": const NotifPage(),
  };

  @override
  Widget build(BuildContext context) {
    final menus = user.menus;

    return Scaffold(
      body: Stack(
        children: [
          // background gradasi
          Container(
            height: 300,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xC7125D72), Color(0x00FFFFFF)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 90, 0, 0),
            child: Column(
              children: [
                const Text(
                  "Dashboard Petugas",
                  style: TextStyle(
                    color: Color(0xFF125D72),
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 60),

                // Monitoring Target (desain khusus)
                SizedBox(
                  height: 150,
                  width: 350,
                  child: InkWell(
                    customBorder: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    onTap: (menus['MONITORING_TARGET'] ?? false)
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MonitoringTarget(),
                              ),
                            );
                          }
                        : null,
                    borderRadius: BorderRadius.circular(15),
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF14A2BA),
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            gradient: const LinearGradient(
                              colors: [Color(0x80125D72), Color(0x8014A2BA)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              left: -20,
                              top: 30,
                              child: Transform.rotate(
                                angle: -15.9 * (3.14159 / 180),
                                child: const Icon(
                                  Icons.person_4_rounded,
                                  color: Color(0x64E7F6F9),
                                  size: 150,
                                ),
                              ),
                            ),
                            Positioned(
                              right: -10,
                              top: 10,
                              child: Transform.rotate(
                                angle: 15.9 * (3.14159 / 180),
                                child: const Icon(
                                  Icons.assignment_turned_in_rounded,
                                  color: Color(0x64E7F6F9),
                                  size: 100,
                                ),
                              ),
                            ),
                            const Center(
                              child: Text(
                                "Monitoring\nTarget",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFFE7F6F9),
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Menu lainnya (role-based)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    defaultMenuWidget(
                      "Cek Pasang\nBaru",
                      menus['APL.001'] ?? false,
                      context,
                      icon: Icons.handyman_rounded,
                      iconSize: 140,
                      iconRotation: 20,
                      iconLeft: -30,
                      iconTop: 20,
                    ),
                    const SizedBox(width: 10),
                    defaultMenuWidget(
                      "Penagihan Piutang\nRagu - Ragu",
                      menus['APL.002'] ?? false,
                      context,
                      icon: Icons.account_balance_wallet_rounded,
                      iconSize: 140,
                      iconRotation: 20,
                      iconLeft: -30,
                      iconTop: 10,
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    defaultMenuWidget(
                      "Penagihan Pasca Bayar",
                      menus['APL.003'] ?? false,
                      context,
                      icon: Icons.payment_rounded,
                      iconSize: 140,
                      iconRotation: -15,
                      iconLeft: 30,
                      iconTop: 10,
                    ),
                    const SizedBox(width: 10),
                    defaultMenuWidget(
                      "Penagihan Prabayar",
                      menus['APL.004'] ?? false,
                      context,
                      icon: Icons.electric_bolt_rounded,
                      iconSize: 150,
                      iconRotation: -15,
                      iconLeft: 30,
                      iconTop: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget defaultMenuWidget(
    String title,
    bool isEnabled,
    BuildContext context, {
    required IconData icon,
    double iconSize = 10,
    double iconRotation = 0,
    double iconLeft = 0,
    double iconTop = 0,
  }) {
    return SizedBox(
      height: 170,
      width: 170,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: isEnabled
                  ? const LinearGradient(
                      colors: [Color(0xFFFFE101), Color(0xFFF6F28F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : const LinearGradient(
                      colors: [Color(0xFFB9B9B9), Color(0xFF939393)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          Positioned(
            left: iconLeft,
            top: iconTop,
            child: Transform.rotate(
              angle: iconRotation * 3.14159 / 180,
              child: Icon(
                icon,
                size: iconSize,
                color: isEnabled
                    ? const Color(0xFFFFFCAA)
                    : const Color(0xFF949494),
              ),
            ),
          ),
          InkWell(
            onTap: isEnabled
                ? () {
                    if (pageMappings[title] != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => pageMappings[title]!),
                      );
                    }
                  }
                : null,
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 12, right: 12, bottom: 20),
                child: Text(
                  title,
                  style: TextStyle(
                    color: isEnabled
                        ? const Color(0xFF14A2BA)
                        : const Color(0xFF525252),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
