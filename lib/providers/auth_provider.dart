import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  static const String _keyIsLoggedIn = 'chipicakes_is_logged_in';
  static const String _keyCashierName = 'chipicakes_cashier_name';
  static const String _keyCashierEmail = 'chipicakes_cashier_email';

  // Akun default kasir agar mudah diuji dan didemokan saat UAS
  static const String defaultEmail = 'kasir@chipicakes.id';
  static const String defaultUsername = 'kasir';
  static const String defaultPassword = 'kasir123';
  static const String defaultDisplayName = 'Kasir ChipiCakes';

  bool _isLoading = false;
  bool _isLoggedIn = false;
  String _cashierName = defaultDisplayName;
  String _cashierEmail = defaultEmail;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String get cashierName => _cashierName;
  String get cashierEmail => _cashierEmail;
  String? get errorMessage => _errorMessage;

  Future<void> checkSession() async {
    _isLoading = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      _isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
      _cashierName = prefs.getString(_keyCashierName) ?? defaultDisplayName;
      _cashierEmail = prefs.getString(_keyCashierEmail) ?? defaultEmail;
      _errorMessage = null;
    } catch (e) {
      _isLoggedIn = false;
      _errorMessage = 'Gagal memeriksa sesi login: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 350));

    final cleanId = identifier.trim().toLowerCase();
    final cleanPass = password.trim();

    final isValidUser =
        (cleanId == defaultEmail || cleanId == defaultUsername) &&
        cleanPass == defaultPassword;

    if (!isValidUser) {
      _isLoading = false;
      _errorMessage = 'Username/email atau kata sandi kasir salah.';
      notifyListeners();
      return false;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setString(_keyCashierName, defaultDisplayName);
      await prefs.setString(_keyCashierEmail, defaultEmail);

      _isLoggedIn = true;
      _cashierName = defaultDisplayName;
      _cashierEmail = defaultEmail;
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal menyimpan sesi login: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyIsLoggedIn);
      await prefs.remove(_keyCashierName);
      await prefs.remove(_keyCashierEmail);
    } finally {
      _isLoggedIn = false;
      _cashierName = defaultDisplayName;
      _cashierEmail = defaultEmail;
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
}
