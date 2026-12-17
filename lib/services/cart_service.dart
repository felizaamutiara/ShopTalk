
import '../models/cart_model.dart';
import 'mola_service.dart';

class CartService {
  // Mengambil keranjang aktif
  static Future<Cart> getCart() async {
    final response = await MolaService.get(
      '/cart',
      requiresAuth: true,
    );

    final data = response['data'];

    if (data is Map) {
      return Cart.fromJson(Map<String, dynamic>.from(data));
    }

    throw Exception('Data keranjang tidak ditemukan.');
  }

  // Menambahkan produk ke keranjang
  static Future<Cart> addToCart({
    required int productId,
    required int quantity,
  }) async {
    final response = await MolaService.post(
      '/cart/items',
      body: {
        'product_id': productId,
        'quantity': quantity,
      },
      requiresAuth: true,
    );

    final data = response['data'];

    if (data is Map) {
      return Cart.fromJson(Map<String, dynamic>.from(data));
    }

    throw Exception('Gagal menambahkan produk ke keranjang.');
  }

  // Mengubah jumlah produk
  static Future<Cart> updateCartItem({
    required int itemId,
    required int quantity,
  }) async {
    final response = await MolaService.put(
      '/cart/items/$itemId',
      body: {
        'quantity': quantity,
      },
      requiresAuth: true,
    );

    final data = response['data'];

    if (data is Map) {
      return Cart.fromJson(Map<String, dynamic>.from(data));
    }

    throw Exception('Gagal memperbarui jumlah produk.');
  }

  // Menghapus satu produk
  static Future<Cart> removeCartItem(int itemId) async {
    final response = await MolaService.delete(
      '/cart/items/$itemId',
      requiresAuth: true,
    );

    final data = response['data'];

    if (data is Map) {
      return Cart.fromJson(Map<String, dynamic>.from(data));
    }

    throw Exception('Gagal menghapus produk.');
  }

  // Mengosongkan seluruh keranjang
  static Future<Cart> clearCart() async {
    final response = await MolaService.delete(
      '/cart',
      requiresAuth: true,
    );

    final data = response['data'];

    if (data is Map) {
      return Cart.fromJson(Map<String, dynamic>.from(data));
    }

    throw Exception('Gagal mengosongkan keranjang.');
  }
}
