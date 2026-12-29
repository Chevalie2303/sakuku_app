import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_account.dart';
import '../services/db_helper.dart';

/// Provider autentikasi akun lokal berbasis SQLite users dan sesi SharedPreferences.
class AuthProvider extends ChangeNotifier {
  static const String _prefEmailKey = 'sakuku_active_email';

  UserAccount? _currentUser;
  bool _initialized = false;

  UserAccount? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isInitialized => _initialized;

  Future<void> init({bool autoDemo = false}) async {
    await DbHelper.instance.seedInitialIfEmpty();
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString(_prefEmailKey);
    if (savedEmail != null && savedEmail.trim().isNotEmpty) {
      _currentUser = await DbHelper.instance.findUserByEmail(savedEmail);
    }
    if (_currentUser == null && autoDemo) {
      _currentUser = await DbHelper.instance.findUserByEmail(DbHelper.demoEmail);
      if (_currentUser != null) {
        await prefs.setString(_prefEmailKey, _currentUser!.email);
      }
    }
    _initialized = true;
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return 'Masukkan email yang valid';
    }
    if (password.isEmpty) {
      return 'Kata sandi wajib diisi';
    }
    final user = await DbHelper.instance.findUserByEmail(cleanEmail);
    if (user == null || user.password != password) {
      return 'Email atau kata sandi tidak cocok';
    }
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefEmailKey, user.email);
    notifyListeners();
    return null;
  }

  Future<String?> register({
    required String nama,
    required String email,
    required String password,
  }) async {
    final cleanNama = nama.trim();
    final cleanEmail = email.trim().toLowerCase();
    if (cleanNama.length < 2) {
      return 'Nama minimal 2 karakter';
    }
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return 'Masukkan email yang valid';
    }
    if (password.length < 6) {
      return 'Kata sandi minimal 6 karakter';
    }
    final existing = await DbHelper.instance.findUserByEmail(cleanEmail);
    if (existing != null) {
      return 'Email sudah terdaftar, silakan masuk';
    }
    final created = await DbHelper.instance.insertUser(
      UserAccount(nama: cleanNama, email: cleanEmail, password: password),
    );
    _currentUser = created;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefEmailKey, created.email);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefEmailKey);
    notifyListeners();
  }
}
