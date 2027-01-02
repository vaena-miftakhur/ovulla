import 'package:shared_preferences/shared_preferences.dart';

class ModeService {
  static Future<void> saveMode(int userId, int modeId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('mode_$userId', modeId);
  }

  // Halaman tujuan setelah login
  static Future<String> nextRoute(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final mode = prefs.getInt('mode_$userId');

    if (mode == 1) return '/promil';
    if (mode == 2) return '/pencegahan';
    return '/pilih-mode';
  }
}