import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/secure_storage_service.dart';

enum AuthStatus { initializing, unauthenticated, authenticated }

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._auth, this._fs, this._secure) {
    _sub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  final AuthService _auth;
  final FirestoreService _fs;
  final SecureStorageService _secure;
  StreamSubscription<User?>? _sub;

  AuthStatus _status = AuthStatus.initializing;
  UserModel? _user;
  bool _busy = false;
  String? _sessionError;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  bool get busy => _busy;
  String? get sessionError => _sessionError;

  void _setBusy(bool v) {
    _busy = v;
    notifyListeners();
  }

  Future<void> _onAuthChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      _user = null;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    _status = AuthStatus.initializing;
    notifyListeners();
    try {
      final profile = await _fs.getUser(firebaseUser.uid);
      if (profile == null) {
        _sessionError = 'Tu cuenta no tiene un perfil registrado. Acude al Ayuntamiento de Tala.';
        await _auth.signOut();
        return;
      }
      if (!profile.activo) {
        _sessionError = 'Tu cuenta está desactivada. Contacta al Ayuntamiento.';
        await _auth.signOut();
        return;
      }
      _user = profile;
      _status = AuthStatus.authenticated;
      await _secure.saveSession(uid: profile.uid, email: profile.email, role: profile.role);
      notifyListeners();
    } catch (e) {
      _sessionError = 'No fue posible cargar tu perfil: $e';
      await _auth.signOut();
    }
  }

  void clearSessionError() {
    _sessionError = null;
    notifyListeners();
  }

  Future<String?> lastEmail() => _secure.lastEmail();

  /// Devuelve null si fue exitoso, o el mensaje de error.
  Future<String?> login(String email, String password) async {
    _sessionError = null;
    _setBusy(true);
    try {
      await _auth.signIn(email, password);
      return null;
    } catch (e) {
      return AuthService.mapError(e);
    } finally {
      _setBusy(false);
    }
  }

  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordReset(email);
      return null;
    } catch (e) {
      return AuthService.mapError(e);
    }
  }

  Future<String?> changeInitialPassword({required String current, required String nueva}) async {
    final u = _user;
    if (u == null) return 'No hay sesión activa';
    if (current == nueva) return 'La nueva contraseña debe ser distinta a la temporal';
    _setBusy(true);
    try {
      await _auth.changePassword(currentPassword: current, newPassword: nueva);
      await _fs.markPasswordChanged(u.uid);
      _user = u.copyWith(mustChangePassword: false);
      return null;
    } catch (e) {
      return AuthService.mapError(e);
    } finally {
      _setBusy(false);
    }
  }

  Future<void> logout() async {
    try {
      await _secure.clearSession();
      await _auth.signOut();
    } catch (e) {
      debugPrint('Error al cerrar sesión: $e');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
