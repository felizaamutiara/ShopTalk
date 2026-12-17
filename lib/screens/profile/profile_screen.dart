
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/mola_service.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import '../history/history_screen.dart';
import '../notification/notification_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profile;
  bool isLoading = true;
  bool isLoggingOut = false;
  bool isSaving = false;
  bool isUploadingAvatar = false;
  String? errorMessage;
  String? avatarUrl;

  final ImagePicker imagePicker = ImagePicker();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> loadProfile() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await MolaService.get(
        '/profile',
        requiresAuth: true,
      );

      final data = response is Map ? response['data'] : null;
      debugPrint('AVATAR PATH: ${data is Map ? data['avatar'] : null}');
debugPrint('AVATAR URL: ${data is Map ? data['avatar_url'] : null}');
      final user = data is Map ? data['user'] : null;
      final profileData = data is Map ? data['profile'] : null;

      if (!mounted) return;

      setState(() {
        profile = user is Map
            ? Map<String, dynamic>.from(user)
            : null;

        if (profile != null) {
          nameController.text = profile!['name']?.toString() ?? '';
          emailController.text = profile!['email']?.toString() ?? '';
          phoneController.text = profile!['phone']?.toString() ?? '';
        }

        final avatar = profileData is Map
            ? profileData['avatar']?.toString()
            : null;

        // Gunakan URL langsung jika API memberikan URL lengkap.
        if (avatar != null && avatar.startsWith('http')) {
          avatarUrl = avatar;
        }

        isLoading = false;

        if (profile == null) {
          errorMessage = 'Data pengguna tidak ditemukan.';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  String profileValue(String key) {
    final value = profile?[key];

    if (value == null || value.toString().trim().isEmpty) {
      return '-';
    }

    return value.toString();
  }

  Future<void> pickAndUploadAvatar() async {
    final XFile? image = await imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    setState(() {
      isUploadingAvatar = true;
    });

    try {
      final response = await ProfileService.uploadAvatar(image);
debugPrint('RESPONS UPLOAD AVATAR: $response');
      if (!mounted) return;

      final data = response is Map ? response['data'] : null;
      final url = data is Map
          ? data['avatar_url']?.toString()
          : null;

      setState(() {
        avatarUrl = url != null && url.startsWith('http')
            ? url
            : null;
        isUploadingAvatar = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil berhasil diperbarui.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isUploadingAvatar = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengunggah foto: $e'),
        ),
      );
    }
  }

  Future<void> removeAvatar() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Foto Profil'),
        content: const Text(
          'Apakah kamu yakin ingin menghapus foto profil?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ProfileService.deleteAvatar();

      if (!mounted) return;

      setState(() {
        avatarUrl = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil berhasil dihapus.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus foto: $e'),
        ),
      );
    }
  }

  void showAvatarOptions() {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: Color(0xFFE88778),
                ),
                title: const Text('Ganti Foto Profil'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  pickAndUploadAvatar();
                },
              ),
              if (avatarUrl != null)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                  title: const Text('Hapus Foto Profil'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    removeAvatar();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> editProfile() async {
    nameController.text = profileValue('name') == '-'
        ? ''
        : profileValue('name');

    emailController.text = profileValue('email') == '-'
        ? ''
        : profileValue('email');

    phoneController.text = profileValue('phone') == '-'
        ? ''
        : profileValue('phone');

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profil'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      if (value == null || !value.contains('@')) {
                        return 'Masukkan email yang valid';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Nomor Telepon',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                Navigator.pop(dialogContext);
                await saveProfile();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE88778),
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> saveProfile() async {
    setState(() {
      isSaving = true;
    });

    try {
      final response = await MolaService.put(
        '/profile',
        requiresAuth: true,
        body: {
          'name': nameController.text.trim(),
          'email': emailController.text.trim(),
          'phone': phoneController.text.trim(),
        },
      );

      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response is Map
                ? response['message']?.toString() ??
                    'Profil berhasil diperbarui.'
                : 'Profil berhasil diperbarui.',
          ),
        ),
      );

      await loadProfile();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui profil: $e'),
        ),
      );
    }
  }

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Logout',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    setState(() {
      isLoggingOut = true;
    });

    try {
      await AuthService.logout();

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoggingOut = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout gagal: $e')),
      );
    }
  }

  void openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const HistoryScreen(),
      ),
    );
  }

  void openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationScreen(),
      ),
    );
  }

  Widget buildAvatar() {
    return GestureDetector(
      onTap: isUploadingAvatar ? null : showAvatarOptions,
      child: Stack(
        children: [
          CircleAvatar(
            radius: 55,
            backgroundColor: const Color(0xFFFCE0D9),
            backgroundImage: avatarUrl != null
                ? NetworkImage(avatarUrl!)
                : null,
            child: avatarUrl == null
                ? const Icon(
                    Icons.person,
                    size: 65,
                    color: Color(0xFFE88778),
                  )
                : null,
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFE88778),
              child: isUploadingAvatar
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(
                      Icons.camera_alt,
                      size: 18,
                      color: Colors.white,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF8F5),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFE88778),
              ),
            )
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: loadProfile,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),

                      buildAvatar(),

                      const SizedBox(height: 16),
                      Text(
                        profileValue('name'),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        profileValue('email'),
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 32),

                      profileItem(
                        icon: Icons.person_outline,
                        title: 'Nama',
                        value: profileValue('name'),
                      ),
                      profileItem(
                        icon: Icons.email_outlined,
                        title: 'Email',
                        value: profileValue('email'),
                      ),
                      profileItem(
                        icon: Icons.phone_outlined,
                        title: 'Nomor Telepon',
                        value: profileValue('phone'),
                      ),

                      const SizedBox(height: 6),

                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: const Icon(
                            Icons.history,
                            color: Color(0xFFE88778),
                          ),
                          title: const Text(
                            'Riwayat Aktivitas',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: const Text(
                            'Lihat aktivitas akun kamu',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: openHistory,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: const Icon(
                            Icons.notifications_outlined,
                            color: Color(0xFFE88778),
                          ),
                          title: const Text(
                            'Notifikasi',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: const Text(
                            'Lihat pemberitahuan akun kamu',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: openNotifications,
                        ),
                      ),

                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: isSaving ? null : editProfile,
                          icon: const Icon(Icons.edit),
                          label: const Text('Edit Profil'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFCE0D9),
                            foregroundColor: const Color(0xFFE88778),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: isLoggingOut ? null : logout,
                          icon: const Icon(Icons.logout),
                          label: isLoggingOut
                              ? const Text('Sedang Logout...')
                              : const Text('Logout'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE88778),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget profileItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFE88778)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
