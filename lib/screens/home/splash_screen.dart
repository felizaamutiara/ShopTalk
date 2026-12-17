
import 'package:flutter/material.dart';

import '../../services/token_storage.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    // Memberi waktu agar splash screen terlihat
    await Future.delayed(const Duration(seconds: 2));

    // Memeriksa token login
    final isLoggedIn = await TokenStorage.isLoggedIn();

    if (!mounted) return;

    // Mengarahkan pengguna sesuai status login
    if (isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: const Color(0xFFE88778),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: Colors.white,
                size: 65,
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'ShopTalk',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE88778),
                letterSpacing: 1,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Discover. Shop. Discuss.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                letterSpacing: 1,
              ),
            ),

            const SizedBox(height: 40),

            const SizedBox(
              width: 25,
              height: 25,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Color(0xFFE88778),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
