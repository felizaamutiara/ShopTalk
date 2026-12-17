
import 'package:image_picker/image_picker.dart';

import '../models/product_model.dart';
import 'mola_service.dart';

class ProductService {
  static Future<List<Product>> getProducts({int page = 1}) async {
    final response = await MolaService.get(
      '/products',
      query: {'page': page.toString()},
    );

    final List<dynamic> products = response['data'] ?? [];
    return products.map((item) => Product.fromJson(item)).toList();
  }

  static Future<Product> getProductById(int id) async {
    final response = await MolaService.get('/products/$id');
    final data = response['data'] ?? response;
    return Product.fromJson(data);
  }

  static Future<List<Product>> searchProducts(String keyword) async {
    final response = await MolaService.get(
      '/products',
      query: {'search': keyword},
    );

    final List<dynamic> products = response['data'] ?? [];
    return products.map((item) => Product.fromJson(item)).toList();
  }

  static Future<List<Product>> getProductsByCategory(int categoryId) async {
    final response = await MolaService.get(
      '/products',
      query: {'category_id': categoryId.toString()},
    );

    final List<dynamic> products = response['data'] ?? [];
    return products.map((item) => Product.fromJson(item)).toList();
  }

  static Future<dynamic> createProduct({
    required String name,
    required String sku,
    required String description,
    required double price,
    required int stock,
    int? categoryId,
    XFile? image,
  }) async {
    final fields = <String, String>{
      'name': name,
      'sku': sku,
      'description': description,
      'price': price.toString(),
      'stock': stock.toString(),
      if (categoryId != null) 'category_id': categoryId.toString(),
      'is_active': '1',
    };

    return MolaService.postMultipart(
      '/products',
      fields: fields,
      image: image,
      requiresAuth: true,
    );
  }

  static Future<dynamic> updateProduct({
    required int id,
    required String name,
    required String sku,
    required String description,
    required double price,
    required int stock,
    int? categoryId,
    XFile? image,
  }) async {
    final fields = <String, String>{
      'name': name,
      'sku': sku,
      'description': description,
      'price': price.toString(),
      'stock': stock.toString(),
      if (categoryId != null) 'category_id': categoryId.toString(),
      'is_active': '1',
    };

    return MolaService.putMultipart(
      '/products/$id',
      fields: fields,
      image: image,
      requiresAuth: true,
    );
  }

  static Future<dynamic> deleteProduct(int id) async {
    return MolaService.delete(
      '/products/$id',
      requiresAuth: true,
    );
  }
}
