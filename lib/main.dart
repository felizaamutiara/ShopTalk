import 'package:flutter/material.dart';

import 'services/token_storage.dart';

import 'screens/admin/product_management_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/home/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/product/product_detail_screen.dart';
import 'screens/category/category_management_screen.dart';

void main() {
  runApp(const ShopTalkApp());
}

class ShopTalkApp extends StatelessWidget {
  const ShopTalkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShopTalk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF8F5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE88778),
          primary: const Color(0xFFE88778),
          secondary: const Color(0xFFFCE0D9),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFF8F5),
          foregroundColor: Colors.black87,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
        '/profile': (context) => const ProfileScreen(),

        '/admin': (context) => const AdminRouteGuard(
              child: AdminDashboardScreen(),
            ),

        '/admin/categories': (context) => const AdminRouteGuard(
              child: CategoryManagementScreen(),
            ),

        '/admin/products': (context) => const AdminRouteGuard(
              child: ProductManagementScreen(),
            ),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/product-detail') {
          final productId = settings.arguments;

          if (productId is int) {
            return MaterialPageRoute(
              builder: (context) => ProductDetailScreen(
                productId: productId,
              ),
            );
          }
        }

        return null;
      },
    );
  }
}

// Pemeriksaan hak akses halaman admin
class AdminRouteGuard extends StatefulWidget {
  final Widget child;

  const AdminRouteGuard({
    super.key,
    required this.child,
  });

  @override
  State<AdminRouteGuard> createState() => _AdminRouteGuardState();
}

class _AdminRouteGuardState extends State<AdminRouteGuard> {
  bool isAuthorized = false;

  @override
  void initState() {
    super.initState();
    checkAccess();
  }

  Future<void> checkAccess() async {
    final loggedIn = await TokenStorage.isLoggedIn();
    final role = await TokenStorage.getRole();

    if (!mounted) return;

    if (loggedIn && role == 'admin') {
      setState(() {
        isAuthorized = true;
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        Navigator.pushNamedAndRemoveUntil(
          context,
          loggedIn ? '/home' : '/login',
          (route) => false,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!isAuthorized) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFFE88778),
          ),
        ),
      );
    }

    return widget.child;
  }
}