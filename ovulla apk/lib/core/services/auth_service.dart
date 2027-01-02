import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class AuthService {
  String _extractErrorMessage(http.Response res, String fallback) {
    try {
      final body = jsonDecode(res.body);
      if (body is Map) {
        final msg = body['message'];
        if (msg is List) return msg.join(', ');
        if (msg != null) return msg.toString();
      }
    } catch (_) {}
    return '$fallback (${res.statusCode})';
  }

  Future register(Map payload) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/auth/register');
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(_extractErrorMessage(res, 'Registrasi gagal'));
    }
    return jsonDecode(res.body) as Map;
  }

  Future login({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/auth/login');
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(_extractErrorMessage(res, 'Login gagal'));
    }
    return jsonDecode(res.body) as Map;
  }

  Future loginGoogle(String idToken) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/auth/google');
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'idToken': idToken}),
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(_extractErrorMessage(res, 'Login Google gagal'));
    }
    return jsonDecode(res.body) as Map;
  }
}
