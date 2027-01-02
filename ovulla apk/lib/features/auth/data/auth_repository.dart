import 'package:ovulla/core/services/auth_service.dart';
import 'package:ovulla/core/services/auth_storage.dart';
import 'package:ovulla/features/auth/data/mode_repository.dart';

class AuthRepository {
  AuthRepository({
    AuthService? authService,
    AuthStorage? authStorage,
    ModeRepository? modeRepository,
  })  : _authService = authService ?? AuthService(),
        _authStorage = authStorage ?? AuthStorage(),
        _modeRepository = modeRepository ?? ModeRepository();

  final AuthService _authService;
  final AuthStorage _authStorage;
  final ModeRepository _modeRepository;

  Future register({
    required String name,
    required String email,
    required String password,
  }) {
    return _authService.register({
      'nama': name.trim(),
      'email': email.trim(),
      'password': password,
    });
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    final res = await _authService.login(
      email: email.trim(),
      password: password,
    );

    final accessToken = res['access_token']?.toString();
    final refreshToken = res['refresh_token']?.toString();

    if (accessToken != null && accessToken.isNotEmpty) {
      await _authStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
        persist: rememberMe,
      );

      try {
        final profile = await _modeRepository.fetchMyProfile();
        await _authStorage.saveProfile(profile); // sesuaikan dengan method di AuthStorage
      } catch (_) {
        // Biarkan login tetap lanjut; layar tujuan bisa fallback fetch ulang
      }
    }

    return res;
  }

  Future<void> loginGoogle(String idToken) async {
    final res = await _authService.loginGoogle(idToken);
    await _authStorage.saveTokens(
      accessToken: res['access_token'].toString(),
      refreshToken: res['refresh_token']?.toString(),
      persist: true,
    );
  }
}
