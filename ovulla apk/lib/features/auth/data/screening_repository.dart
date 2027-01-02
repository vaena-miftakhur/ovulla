import 'dart:convert';
import 'package:ovulla/core/services/api_client.dart';

class ScreeningRepository {
  final _apiClient = ApiClient();

  Future<List<dynamic>> fetchMine() async {
    final res = await _apiClient.get('/screenings/me', auth: true);
    if (res.statusCode != 200) {
      throw Exception('Gagal memuat riwayat (${res.statusCode})');
    }
    return jsonDecode(res.body) as List<dynamic>;
  }

  Future<void> save({
    required String label,
    required int skor,
    required int skorMaks,
    required String tingkatRisiko,
  }) async {
    final res = await _apiClient.post(
      '/screenings/me',
      auth: true,
      body: {
        'label': label,
        'skor': skor,
        'skorMaks': skorMaks,
        'tingkatRisiko': tingkatRisiko,
      },
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Gagal menyimpan (${res.statusCode}): ${res.body}');
    }
  }
}