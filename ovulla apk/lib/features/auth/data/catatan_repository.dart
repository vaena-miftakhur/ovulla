import 'dart:convert';
import 'package:ovulla/core/services/api_client.dart';

class CatatanRepository {
  final _apiClient = ApiClient();

  Future<List<dynamic>> fetchMine() async {
    final res = await _apiClient.get('/catatan/me', auth: true);
    if (res.statusCode != 200) {
      throw Exception('Gagal memuat catatan (${res.statusCode})');
    }
    return jsonDecode(res.body) as List<dynamic>;
  }
}