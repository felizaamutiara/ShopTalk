
import '../models/notification_model.dart';
import 'mola_service.dart';

class NotificationService {
  // Mengambil daftar notifikasi
  static Future<List<NotificationModel>> getNotifications() async {
    final response = await MolaService.get(
      '/notifications',
      requiresAuth: true,
    );

    final data = response['data'];

    if (data is List) {
      return data
          .whereType<Map>()
          .map(
            (item) => NotificationModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }

    throw Exception('Data notifikasi tidak ditemukan.');
  }

  // Mengambil detail notifikasi
  static Future<NotificationModel> getNotificationDetail(
    int id,
  ) async {
    final response = await MolaService.get(
      '/notifications/$id',
      requiresAuth: true,
    );

    final data = response['data'];

    if (data is Map) {
      return NotificationModel.fromJson(
        Map<String, dynamic>.from(data),
      );
    }

    throw Exception('Detail notifikasi tidak ditemukan.');
  }

  // Menandai satu notifikasi sudah dibaca
  static Future<void> markAsRead(int id) async {
    await MolaService.put(
      '/notifications/$id/read',
      requiresAuth: true,
      body: {},
    );
  }

  // Menandai semua notifikasi sudah dibaca
  static Future<void> markAllAsRead() async {
    await MolaService.put(
      '/notifications/read-all',
      requiresAuth: true,
      body: {},
    );
  }

  // Menghapus satu notifikasi
  static Future<void> deleteNotification(int id) async {
    await MolaService.delete(
      '/notifications/$id',
      requiresAuth: true,
    );
  }

  // Menghapus semua notifikasi
  static Future<void> deleteAllNotifications() async {
    await MolaService.delete(
      '/notifications',
      requiresAuth: true,
    );
  }
}
