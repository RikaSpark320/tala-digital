import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Almacenamiento cifrado (Android Keystore) para datos de sesión y preferencias.
class SecureStorageService {
  SecureStorageService()
      : _storage = const FlutterSecureStorage(
          aOptions: AndroidOptions(encryptedSharedPreferences: true),
        );

  final FlutterSecureStorage _storage;

  static const _kUid = 'session_uid';
  static const _kEmail = 'session_email';
  static const _kRole = 'session_role';
  static const _kTheme = 'pref_theme_mode';

  Future<void> saveSession({required String uid, required String email, required String role}) async {
    try {
      await _storage.write(key: _kUid, value: uid);
      await _storage.write(key: _kEmail, value: email);
      await _storage.write(key: _kRole, value: role);
    } catch (_) {
      // El almacenamiento seguro no debe bloquear el flujo de la app.
    }
  }

  Future<String?> lastEmail() async {
    try {
      return await _storage.read(key: _kEmail);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSession() async {
    try {
      await _storage.delete(key: _kUid);
      await _storage.delete(key: _kRole);
    } catch (_) {}
  }

  Future<String?> readTheme() async {
    try {
      return await _storage.read(key: _kTheme);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveTheme(String value) async {
    try {
      await _storage.write(key: _kTheme, value: value);
    } catch (_) {}
  }
}
