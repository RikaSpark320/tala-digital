import 'package:flutter/material.dart';

import '../services/secure_storage_service.dart';

class ThemeViewModel extends ChangeNotifier {
  ThemeViewModel(this._storage);

  final SecureStorageService _storage;
  ThemeMode _mode = ThemeMode.light;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> load() async {
    final v = await _storage.readTheme();
    _mode = v == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggle() async {
    _mode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await _storage.saveTheme(isDark ? 'dark' : 'light');
  }
}
