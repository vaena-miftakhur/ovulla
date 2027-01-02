import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'auth_storage.dart';

class ApiClient {
  ApiClient({AuthStorage? storage}) : _storage = storage ?? AuthStorage();
  final AuthStorage _storage;

  Future _headers({bool auth = true}) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      final token = await _storage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future get(String path, {bool auth = true}) async {
    final headers = await _headers(auth: auth);
    return http.get(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: headers as Map<String, String>,
    );
  }

  Future post(String path, {Object? body, bool auth = true}) async {
    final headers = await _headers(auth: auth);
    return http.post(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: headers as Map<String, String>,
      body: body == null ? null : jsonEncode(body),
    );
  }

  Future patch(String path, {Object? body, bool auth = true}) async {
    final headers = await _headers(auth: auth);
    return http.patch(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: headers as Map<String, String>,
      body: body == null ? null : jsonEncode(body),
    );
  }
}
