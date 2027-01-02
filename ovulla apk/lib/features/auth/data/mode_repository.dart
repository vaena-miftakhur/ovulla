import 'dart:convert';
import 'package:ovulla/core/enums/app_mode.dart';
import 'package:ovulla/core/services/api_client.dart';

class ModeRepository {
  ModeRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();
  final ApiClient _apiClient;

  Future fetchModes() async {
    final res = await _apiClient.get('/modes', auth: true);
    final decoded = _decode(res.statusCode, res.body, 'Gagal memuat mode');
    if (decoded is List) return decoded;
    if (decoded is Map && decoded['data'] is List) return decoded['data'];
    return const [];
  }

  Future fetchMyProfile() async {
    final res = await _apiClient.get('/profile', auth: true);
    final decoded = _decode(res.statusCode, res.body, 'Gagal memuat profil');
    return decoded is Map ? decoded : <dynamic, dynamic>{};
  }

  Future selectUserMode(AppMode mode, {int? modeId}) async {
    final payload = modeId != null
        ? {'modeId': modeId}
        : {'kode': mode.apiValue};

    final res = await _apiClient.patch('/profile/mode', body: payload, auth: true);
    final decoded = _decode(res.statusCode, res.body, 'Gagal menyimpan mode');
    return decoded is Map ? decoded : <dynamic, dynamic>{};
  }

  Future<void> updateProfile(String nama, String email) async {
    final res = await _apiClient.patch(
      '/profile',
      body: {'nama': nama, 'email': email},
      auth: true,
    );
    _decode(res.statusCode, res.body, 'Gagal menyimpan profil');
  }

  Future<void> changePassword(String lama, String baru) async {
    final res = await _apiClient.patch(
      '/profile/password',
      body: {'kata_sandi_lama': lama, 'kata_sandi_baru': baru},
      auth: true,
    );
    _decode(res.statusCode, res.body, 'Gagal mengubah kata sandi');
  }

  dynamic _decode(int statusCode, String body, String fallback) {
    dynamic decoded;
    if (body.isNotEmpty) {
      try {
        decoded = jsonDecode(body);
      } catch (_) {}
    }
    if (statusCode < 200 || statusCode >= 300) {
      var msg = '$fallback ($statusCode)';
      if (decoded is Map && decoded['message'] != null) {
        final m = decoded['message'];
        msg = m is List ? m.join(', ') : m.toString();
      }
      throw Exception(msg);
    }
    return decoded;
  }
}
