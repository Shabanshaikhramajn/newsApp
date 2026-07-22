import 'package:shared_preferences/shared_preferences.dart';

class AuthLocal {
  static const _emailKey = 'email';
  static const _loggedInKey = 'logged_in';

  Future<void> saveLogin(String email) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_emailKey, email);
    await p.setBool(_loggedInKey, true);
  }

  Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_loggedInKey, false);
  }

  Future<(bool, String?)> status() async {
    final p = await SharedPreferences.getInstance();
    final logged = p.getBool(_loggedInKey) ?? false;
    final email = p.getString(_emailKey);
    return (logged, email);
  }
}
