import 'package:shared_preferences/shared_preferences.dart';

class AuthLocalDataSource {
  static const String _keyUserId = 'yhq_user_id';
  static const String _keyUsername = 'yhq_username';
  static const String _keyLanguage = 'yhq_language';
  static const String _keyIsLoggedIn = 'yhq_is_logged_in';

  final SharedPreferences _prefs;

  AuthLocalDataSource(this._prefs);

  bool isLoggedIn() {
    return _prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  String? getUserId() {
    return _prefs.getString(_keyUserId);
  }

  String? getUsername() {
    return _prefs.getString(_keyUsername);
  }

  String getLanguage() {
    return _prefs.getString(_keyLanguage) ?? 'uz';
  }

  Future<void> saveUser({
    required String id,
    required String username,
    required String language,
  }) async {
    await _prefs.setBool(_keyIsLoggedIn, true);
    await _prefs.setString(_keyUserId, id);
    await _prefs.setString(_keyUsername, username);
    await _prefs.setString(_keyLanguage, language);
  }

  Future<void> setLanguage(String lang) async {
    await _prefs.setString(_keyLanguage, lang);
  }

  Future<void> clear() async {
    await _prefs.setBool(_keyIsLoggedIn, false);
    await _prefs.remove(_keyUserId);
    await _prefs.remove(_keyUsername);
    await _prefs.remove('is_pro');
  }
}
