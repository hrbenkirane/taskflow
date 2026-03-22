import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _themeKey = 'theme_mode';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';
  static const String _notificationsEnabledKey = 'notifications_enabled';
  static const String _sortOrderKey = 'sort_order';

  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  static Future<PreferencesService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesService(prefs);
  }

  // Theme
  bool get isDarkMode => _prefs.getBool(_themeKey) ?? false;
  Future<void> setDarkMode(bool value) => _prefs.setBool(_themeKey, value);

  // Auth
  bool get isLoggedIn => _prefs.getBool(_isLoggedInKey) ?? false;
  Future<void> setLoggedIn(bool value) => _prefs.setBool(_isLoggedInKey, value);

  // User
  String get userName => _prefs.getString(_userNameKey) ?? '';
  Future<void> setUserName(String value) =>
      _prefs.setString(_userNameKey, value);

  String get userEmail => _prefs.getString(_userEmailKey) ?? '';
  Future<void> setUserEmail(String value) =>
      _prefs.setString(_userEmailKey, value);

  // Notifications
  bool get notificationsEnabled =>
      _prefs.getBool(_notificationsEnabledKey) ?? true;
  Future<void> setNotificationsEnabled(bool value) =>
      _prefs.setBool(_notificationsEnabledKey, value);

  // Sort
  String get sortOrder => _prefs.getString(_sortOrderKey) ?? 'date';
  Future<void> setSortOrder(String value) =>
      _prefs.setString(_sortOrderKey, value);

  Future<void> clearAll() => _prefs.clear();
}
