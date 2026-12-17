
import 'package:image_picker/image_picker.dart';
import 'mola_service.dart';

class ProfileService {
  // Upload foto profil
  static Future<dynamic> uploadAvatar(XFile image) async {
    final bytes = await image.readAsBytes();

    if (bytes.length > 2 * 1024 * 1024) {
      throw Exception('Ukuran foto maksimal 2 MB.');
    }

    final extension = image.name.split('.').last.toLowerCase();

    if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
      throw Exception(
        'Format foto harus JPG, JPEG, PNG, atau WEBP.',
      );
    }

    return await MolaService.postMultipart(
      '/profile/avatar',
      fields: {},
      image: image,
      imageField: 'avatar',
      requiresAuth: true,
    );
  }

  // Hapus foto profil
  static Future<dynamic> deleteAvatar() async {
    return await MolaService.delete(
      '/profile/avatar',
      requiresAuth: true,
    );
  }
}
