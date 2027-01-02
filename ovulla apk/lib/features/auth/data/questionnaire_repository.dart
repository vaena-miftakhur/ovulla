import 'dart:convert';
import 'package:ovulla/core/enums/app_mode.dart';
import 'package:ovulla/core/services/api_client.dart';

class QuestionnaireRepository {
  final _apiClient = ApiClient();

  Future<void> save(Map<String, dynamic> data) async {
    final res = await _apiClient.post(
      '/transactions/onboarding',
      auth: true,
      body: {
        'mode_id': data['mode'] == AppMode.promil ? 1 : 3,
        'tanggal_lahir': data['tanggal_lahir'],
        'daftar_tanggal_haid':
            (data['daftar_tanggal_haid'] as List).join(','),
        'durasi_haid': '${data['durasi_haid']}',
        'tingkat_nyeri_haid': data['tingkat_nyeri_haid'],
        'tinggi_badan_cm': '${data['tinggi_badan_cm']}',
        'berat_badan_kg': '${data['berat_badan_kg']}',
      },
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Gagal menyimpan (${res.statusCode}): ${res.body}');
    }
  }

  // Ambil data kuesioner, bentuknya disamakan dengan CycleDataStore
  Future<Map<String, dynamic>?> load(AppMode mode) async {
    final res = await _apiClient.get('/transactions/onboarding', auth: true);
    if (res.statusCode != 200) return null;

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (data.isEmpty) return null;

    final daftar = (data['daftar_tanggal_haid'] as String).split(',')..sort();
    final tanggal = daftar.map(DateTime.parse).toList();
    final durasi = int.parse(data['durasi_haid']);
    final tinggi = double.parse(data['tinggi_badan_cm']);
    final berat = double.parse(data['berat_badan_kg']);
    final nyeri = data['tingkat_nyeri_haid'];

    return {
      'mode': mode,
      'mode_aktif': mode.apiValue,
      'birthDate': DateTime.parse(data['tanggal_lahir']),
      'tanggal_lahir': data['tanggal_lahir'],
      'lastPeriodDate': tanggal.last,
      'lastPeriodDates': tanggal,
      'tanggal_haid_terakhir': daftar.last,
      'daftar_tanggal_haid': daftar,
      'periodDuration': durasi,
      'durasi_haid': durasi,
      'cycleLength': int.parse(data['lama_siklus'] ?? '28'),
      'lama_siklus': int.parse(data['lama_siklus'] ?? '28'),
      'menstrualPainLevel': nyeri,
      'tingkat_nyeri_haid': nyeri,
      'heightCm': tinggi,
      'tinggi_badan_cm': tinggi,
      'weightKg': berat,
      'berat_badan_kg': berat,
      'bmi': berat / ((tinggi / 100) * (tinggi / 100)),
    };
  }

  Future<void> updateSiklus(int lamaSiklus, int durasi) async {
    final res = await _apiClient.patch(
      '/transactions/onboarding',
      body: {'lama_siklus': lamaSiklus, 'durasi_menstruasi': durasi},
    );
    if (res.statusCode != 200) {
      throw Exception('Gagal menyimpan (${res.statusCode}): ${res.body}');
    }
  }
}