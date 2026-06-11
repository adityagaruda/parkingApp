import 'package:shared_preferences/shared_preferences.dart';

class PrefService {
  static Future<void> saveUserData({
    required String token,
    required String name,
    required String email,
    required int id,
  }) async {

    final prefs =
    await SharedPreferences.getInstance();

    await prefs.setString(
      "token",
      token,
    );

    await prefs.setString(
      "name",
      name,
    );

    await prefs.setString(
      "email",
      email,
    );

    await prefs.setInt(
      "id",
      id,
    );
  }

  /// GET TOKEN

  static Future<String> getToken() async {

    final prefs =
    await SharedPreferences.getInstance();

    return prefs.getString("token") ?? "";
  }

  /// GET NAME

  static Future<String> getName() async {

    final prefs =
    await SharedPreferences.getInstance();

    return prefs.getString("name") ?? "";
  }

  /// GET EMAIL

  static Future<String> getEmail() async {

    final prefs =
    await SharedPreferences.getInstance();

    return prefs.getString("email") ?? "";
  }

  /// GET USER ID

  static Future<int> getId() async {

    final prefs =
    await SharedPreferences.getInstance();

    return prefs.getInt("id") ?? 0;
  }

  /// CHECK LOGIN

  static Future<bool> isLoggedIn() async {

    final prefs =
    await SharedPreferences.getInstance();

    String token =
        prefs.getString("token") ?? "";

    return token.isNotEmpty;
  }

  /// LOGOUT

  static Future<void> logout() async {

    final prefs =
    await SharedPreferences.getInstance();

    await prefs.clear();
  }
  static Future<bool> isLogin() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getBool("isLogin") ?? false;
  }

  static Future<bool> isTokenValid() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";
    return token.isNotEmpty;
  }
}