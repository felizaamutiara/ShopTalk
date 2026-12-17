import 'package:flutter/material.dart';
import '../models/history_model.dart';
import 'mola_service.dart';

class HistoryService {
  static Future<List<History>> getHistories() async {
    final response = await MolaService.get(
      '/histories',
      requiresAuth: true,
    );
    debugPrint('RESPONS HISTORY: $response');

    final data = response['data'];

    if (data is List) {
      return data
          .whereType<Map>()
          .map(
            (item) => History.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }

    throw Exception('Data riwayat tidak ditemukan.');
  }

  static Future<History> getHistoryDetail(int id) async {
    final response = await MolaService.get(
      '/histories/$id',
      requiresAuth: true,
    );

    final data = response['data'];

    if (data is Map) {
      return History.fromJson(
        Map<String, dynamic>.from(data),
      );
    }

    throw Exception('Detail riwayat tidak ditemukan.');
  }
}
