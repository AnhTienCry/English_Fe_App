import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_client.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import '../widgets/appbar_widget.dart';
import '../widgets/BottomNav_Widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? accessToken;
  Map<String, dynamic>? profile;
  String? error;

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');
    setState(() => accessToken = token);
    if (token != null && token.isNotEmpty) {
      fetchProfile();
    }
  }

  Future<void> fetchProfile() async {
    try {
      final res = await dio.get('/protected/me');
      setState(() {
        profile = res.data;
        error = null;
      });
    } catch (e) {
      setState(() {
        profile = null;
        error = 'Không thể lấy thông tin người dùng';
      });
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('accessToken');
    await prefs.remove('refreshToken');
    setState(() {
      accessToken = null;
      profile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(
        title: 'English Home',
        actions: [
          if (accessToken == null)
            IconButton(
              icon: const Icon(Icons.login),
              tooltip: 'Đăng nhập',
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
                checkLogin(); // reload state after login
              },
            )
          else
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Đăng xuất',
              onPressed: logout,
            ),
        ],
      ),
      body: Center(
        child: accessToken != null && profile != null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Xin chào, ${profile!['email'] ?? ''}',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ProfileScreen()),
                );
              },
              child: const Text('Xem hồ sơ'),
            ),
          ],
        )
            : const Text(
          'Chào mừng đến English App!',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
