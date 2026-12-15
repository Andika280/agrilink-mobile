import 'package:flutter/material.dart';
import 'models/user_model.dart';
import 'pages/modul1_andika/admin_dashboard_page.dart';
import 'pages/modul1_andika/beranda_page.dart';
import 'pages/modul1_andika/login_page.dart';
import 'pages/modul1_andika/marketplace_page.dart';
import 'pages/modul1_andika/splash_page.dart';
import 'pages/modul2_adisty/edukasi_page.dart';
import 'pages/modul2_adisty/petani_dashboard_page.dart';
import 'pages/modul3_bagas/cuaca_page.dart';
import 'pages/modul3_bagas/profil_page.dart';
import 'services/auth_service.dart';

void main() {
  runApp(const AgrilinkApp());
}

class AgrilinkApp extends StatelessWidget {
  const AgrilinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Agrilink ID',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          primary: const Color(0xFF2E7D32),
          secondary: const Color(0xFFFF9800),
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F8F6),
        useMaterial3: true,
      ),
      home: const SplashPage(),
    );
  }
}

class MainNavigationPage extends StatefulWidget {
  final UserModel? initialUser;

  const MainNavigationPage({
    super.key,
    this.initialUser,
  });

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  final AuthService _authService = AuthService();
  int _selectedIndex = 0;
  bool _focusMarketplaceSearch = false;
  UserModel? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.initialUser;
  }

  void _onTabSelected(int index, {bool focusSearch = false}) {
    setState(() {
      _selectedIndex = index;
      _focusMarketplaceSearch = (index == 1) ? focusSearch : false;
    });
  }

  void _handleLoginSuccess(UserModel user) {
    setState(() {
      _currentUser = user;
      _selectedIndex = 4;
      _focusMarketplaceSearch = false;
    });
  }

  Future<void> _handleLogout() async {
    await _authService.logout();
    if (!mounted) return;
    setState(() {
      _currentUser = null;
      _selectedIndex = 0;
      _focusMarketplaceSearch = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Berhasil logout dari Agrilink ID.')),
    );
  }

Widget _buildAkunTab() {
    if (_currentUser == null) {
      return LoginPage(onLoginSuccess: _handleLoginSuccess);
    }
    if (_currentUser!.isAdmin) {
      return AdminDashboardPage(
        currentUser: _currentUser!,
        onLogout: _handleLogout,
      );
    }
    return ProfilPage(currentUser: _currentUser!, onLogout: _handleLogout);
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      BerandaPage(
        currentUser: _currentUser,
        onNavigateTab: _onTabSelected,
      ),
      MarketplacePage(autoFocusSearch: _focusMarketplaceSearch),
      const CuacaPage(),
      const EdukasiPage(),
      _buildAkunTab(),
    ];

    return Scaffold(
      body: SafeArea(
        child: pages[_selectedIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (idx) => _onTabSelected(idx),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2E7D32),
        unselectedItemColor: Colors.grey.shade600,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront),
            label: 'Marketplace',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.cloud_outlined),
            activeIcon: Icon(Icons.cloud),
            label: 'Cuaca',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.ondemand_video_outlined),
            activeIcon: Icon(Icons.ondemand_video),
            label: 'Edukasi',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              _currentUser == null
                  ? Icons.login
                  : (_currentUser!.isAdmin
                      ? Icons.admin_panel_settings_outlined
                      : Icons.person_outline),
            ),
            label: _currentUser == null
                ? 'Login'
                : (_currentUser!.isAdmin ? 'Admin' : 'Akun'),
          ),
        ],
      ),
    );
  }
}