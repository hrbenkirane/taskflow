import 'package:flutter/foundation.dart';
import '../services/preferences_service.dart';

class AuthProvider extends ChangeNotifier {
  final PreferencesService _prefs;
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String _userName = '';
  String _userEmail = '';

  AuthProvider(this._prefs) {
    _loadAuthState();
  }

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String get userName => _userName;
  String get userEmail => _userEmail;

  void _loadAuthState() {
    _isLoggedIn = _prefs.isLoggedIn;
    _userName = _prefs.userName;
    _userEmail = _prefs.userEmail;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    if (email.isNotEmpty && password.length >= 6) {
      _isLoggedIn = true;
      _userEmail = email;
      _userName = email.split('@').first;

      await _prefs.setLoggedIn(true);
      await _prefs.setUserEmail(email);
      await _prefs.setUserName(_userName);

      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    if (name.isNotEmpty && email.isNotEmpty && password.length >= 6) {
      _isLoggedIn = true;
      _userName = name;
      _userEmail = email;

      await _prefs.setLoggedIn(true);
      await _prefs.setUserName(name);
      await _prefs.setUserEmail(email);

      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _userName = '';
    _userEmail = '';

    await _prefs.setLoggedIn(false);
    await _prefs.setUserName('');
    await _prefs.setUserEmail('');

    notifyListeners();
  }

  Future<void> updateProfile({String? name, String? email}) async {
    if (name != null) {
      _userName = name;
      await _prefs.setUserName(name);
    }
    if (email != null) {
      _userEmail = email;
      await _prefs.setUserEmail(email);
    }
    notifyListeners();
  }
}
