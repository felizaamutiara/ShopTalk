
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/review_model.dart';

class ReviewService {
  static const String _storageKey = 'product_reviews';

  // Mengambil semua ulasan untuk produk tertentu
  static Future<List<Review>> getReviews(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_storageKey);

    if (data == null) return [];

    final List<dynamic> decoded = jsonDecode(data);

    return decoded
        .map((item) => Review.fromJson(item))
        .where((review) => review.productId == productId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Menambahkan ulasan baru
  static Future<void> addReview(Review review) async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_storageKey);

    List<dynamic> reviews = [];

    if (data != null) {
      reviews = jsonDecode(data);
    }

    reviews.add(review.toJson());

    await prefs.setString(_storageKey, jsonEncode(reviews));
  }
}
