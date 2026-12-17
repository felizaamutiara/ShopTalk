
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  final Color primaryColor = const Color(0xFFE88778);

  Future<void> logout(BuildContext context) async {
    try {
      await AuthService.logout();
    } catch (_) {
      // Tetap arahkan ke login jika server logout gagal.
    }

    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Selamat Datang, Admin!',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Kelola kategori dan produk ShopTalk di sini.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 28),

            const Text(
              'Menu Pengelolaan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),

            _menuCard(
              context,
              icon: Icons.category_outlined,
              title: 'Kelola Kategori',
              description: 'Tambah, edit, dan hapus kategori.',
              onTap: () {
                Navigator.pushNamed(context, '/admin/categories');
              },
            ),
            const SizedBox(height: 12),

            _menuCard(
              context,
              icon: Icons.inventory_2_outlined,
              title: 'Kelola Produk',
              description: 'Tambah dan atur produk berdasarkan kategori.',
              onTap: () {
                Navigator.pushNamed(context, '/admin/products');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFFCE0D9),
          child: Icon(icon, color: primaryColor),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(description),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
