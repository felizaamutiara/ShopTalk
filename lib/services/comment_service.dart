
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class CommentService {
  // Mengambil semua komentar
  static Future<dynamic> getComments({
    int limit = 20,
    int skip = 0,
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.commentsBaseUrl}/comments',
    ).replace(
      queryParameters: {
        'limit': limit.toString(),
        'skip': skip.toString(),
      },
    );

    final response = await http.get(uri);
    return _handleResponse(response);
  }

  // Mengambil detail komentar berdasarkan ID
  static Future<dynamic> getCommentById(int id) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.commentsBaseUrl}/comments/$id'),
    );

    return _handleResponse(response);
  }

  // Mengambil komentar berdasarkan post ID
  static Future<dynamic> getCommentsByPost(int postId) async {
    final response = await http.get(
      Uri.parse(
        '${ApiConfig.commentsBaseUrl}/comments/post/$postId',
      ),
    );

    return _handleResponse(response);
  }

  // Menambahkan komentar
  static Future<dynamic> addComment({
    required String body,
    required int postId,
    required int userId,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.commentsBaseUrl}/comments/add'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'body': body,
        'postId': postId,
        'userId': userId,
      }),
    );

    return _handleResponse(response);
  }

  // Mengubah komentar
  static Future<dynamic> updateComment({
    required int id,
    required String body,
  }) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.commentsBaseUrl}/comments/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'body': body}),
    );

    return _handleResponse(response);
  }

  // Menghapus komentar
  static Future<dynamic> deleteComment(int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.commentsBaseUrl}/comments/$id'),
    );

    return _handleResponse(response);
  }

  // Memeriksa respons server
  static dynamic _handleResponse(http.Response response) {
    final data = response.body.isNotEmpty
        ? jsonDecode(response.body)
        : null;

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    throw Exception('Request gagal: ${response.statusCode}');
  }
}
