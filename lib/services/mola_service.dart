
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config/api_config.dart';
import 'token_storage.dart';

class MolaService {
  static Future<Map<String, String>> _headers({
    bool requiresAuth = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'api-key': ApiConfig.molaApiKey,
    };

    if (requiresAuth) {
      final token = await TokenStorage.getToken();

      if (token == null || token.isEmpty) {
        throw Exception('Silakan login terlebih dahulu.');
      }

      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  static dynamic _handleResponse(http.Response response) {
    dynamic data;

    try {
      data = response.body.isNotEmpty
          ? jsonDecode(response.body)
          : null;
    } catch (_) {
      data = null;
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    throw Exception(
      data is Map
          ? data['message'] ?? 'Terjadi kesalahan pada server.'
          : 'Request gagal: ${response.statusCode}',
    );
  }

  static Future<dynamic> get(
    String endpoint, {
    Map<String, String>? query,
    bool requiresAuth = false,
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.molaBaseUrl}$endpoint',
    ).replace(queryParameters: query);

    final response = await http.get(
      uri,
      headers: await _headers(requiresAuth: requiresAuth),
    );

    return _handleResponse(response);
  }

  static Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = false,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.molaBaseUrl}$endpoint'),
      headers: {
        ...await _headers(requiresAuth: requiresAuth),
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body ?? {}),
    );

    return _handleResponse(response);
  }

  static Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = false,
  }) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.molaBaseUrl}$endpoint'),
      headers: {
        ...await _headers(requiresAuth: requiresAuth),
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body ?? {}),
    );

    return _handleResponse(response);
  }

  static Future<dynamic> delete(
    String endpoint, {
    bool requiresAuth = false,
  }) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.molaBaseUrl}$endpoint'),
      headers: await _headers(requiresAuth: requiresAuth),
    );

    return _handleResponse(response);
  }

  // Upload data dan gambar menggunakan multipart/form-data
  static Future<dynamic> postMultipart(
    String endpoint, {
    required Map<String, String> fields,
    XFile? image,
    String imageField = 'image',
    bool requiresAuth = false,
  }) async {
    return _sendMultipart(
      'POST',
      endpoint,
      fields: fields,
      image: image,
      imageField: imageField,
      requiresAuth: requiresAuth,
    );
  }

  static Future<dynamic> putMultipart(
    String endpoint, {
    required Map<String, String> fields,
    XFile? image,
    String imageField = 'image',
    bool requiresAuth = false,
  }) async {
    return _sendMultipart(
      'POST',
      endpoint,
      fields: {
        ...fields,
        '_method': 'PUT',
      },
      image: image,
      imageField: imageField,
      requiresAuth: requiresAuth,
    );
  }

  static Future<dynamic> _sendMultipart(
    String method,
    String endpoint, {
    required Map<String, String> fields,
    XFile? image,
    required String imageField,
    required bool requiresAuth,
  }) async {
    final request = http.MultipartRequest(
      method,
      Uri.parse('${ApiConfig.molaBaseUrl}$endpoint'),
    );

    request.headers.addAll(
      await _headers(requiresAuth: requiresAuth),
    );

    request.fields.addAll(fields);

    if (image != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          imageField,
          await image.readAsBytes(),
          filename: image.name,
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(
      streamedResponse,
    );

    return _handleResponse(response);
  }
}
