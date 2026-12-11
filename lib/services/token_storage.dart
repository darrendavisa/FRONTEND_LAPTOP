import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const _key = 'token';

  static Future<void> simpan(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, token);
  }

  static Future<String?> ambil() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  static Future<void> hapus() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}