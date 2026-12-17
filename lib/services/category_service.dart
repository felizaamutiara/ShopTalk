
import 'package:image_picker/image_picker.dart';
import 'mola_service.dart';

class CategoryService {
  // GET semua kategori
  static Future<List<dynamic>> getCategories() async {
    final response = await MolaService.get('/categories');

    if (response is Map && response['data'] is List) {
      return response['data'] as List<dynamic>;
    }

    return [];
  }

  // GET detail kategori
  static Future<Map<String, dynamic>> getCategoryById(
    int id,
  ) async {
    final response = await MolaService.get('/categories/$id');

    if (response is Map && response['data'] is Map) {
      return Map<String, dynamic>.from(response['data']);
    }

    throw Exception('Data kategori tidak ditemukan.');
  }

  // POST tambah kategori
  static Future<dynamic> createCategory({
    required String name,
    String? slug,
    String? description,
    bool isActive = true,
    XFile? image,
  }) async {
    final fields = <String, String>{
      'name': name,
      'is_active': isActive ? '1' : '0',
      if (slug != null && slug.isNotEmpty) 'slug': slug,
      if (description != null && description.isNotEmpty)
        'description': description,
    };

    return MolaService.postMultipart(
      '/categories',
      fields: fields,
      image: image,
      requiresAuth: true,
    );
  }

  // PUT ubah kategori
  static Future<dynamic> updateCategory({
    required int id,
    required String name,
    String? slug,
    String? description,
    bool isActive = true,
    XFile? image,
  }) async {
    final fields = <String, String>{
      'name': name,
      'is_active': isActive ? '1' : '0',
      if (slug != null && slug.isNotEmpty) 'slug': slug,
      if (description != null) 'description': description,
    };

    if (image == null) {
      return MolaService.put(
        '/categories/$id',
        body: {
          'name': name,
          if (slug != null && slug.isNotEmpty) 'slug': slug,
          if (description != null) 'description': description,
          'is_active': isActive,
        },
        requiresAuth: true,
      );
    }

    return MolaService.putMultipart(
      '/categories/$id',
      fields: fields,
      image: image,
      requiresAuth: true,
    );
  }

  // DELETE kategori
  static Future<dynamic> deleteCategory(int id) async {
    return MolaService.delete(
      '/categories/$id',
      requiresAuth: true,
    );
  }
}
