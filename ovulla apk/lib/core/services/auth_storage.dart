import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStorage {
  static const _storage = FlutterSecureStorage();
  static String? _accessToken;
  static String? _refreshToken;
  static bool _rememberMe = false;
  static Map<String, dynamic>? _profile;

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
    bool persist = false,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _rememberMe = persist;

    // disimpan di HP hanya kalau Remember Me dicentang
    if (persist) {
      await _storage.write(key: 'access_token', value: accessToken);
      await _storage.write(key: 'refresh_token', value: refreshToken);
    } else {
      await _storage.deleteAll();
    }
  }

  Future<void> saveProfile(Map<String, dynamic> profile) async {
    _profile = Map<String, dynamic>.from(profile);
  }

  Future<Map<String, dynamic>?> getProfile() async => _profile;

  Future<String?> getAccessToken() async =>
      _accessToken ??= await _storage.read(key: 'access_token');
  Future<String?> getRefreshToken() async =>
      _refreshToken ??= await _storage.read(key: 'refresh_token');
  bool get rememberMe => _rememberMe;

  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
    _rememberMe = false;
    _profile = null;
    await _storage.deleteAll();
  }
}