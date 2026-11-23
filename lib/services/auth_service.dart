import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
  static const _secondaryAppName = 'TalaSecondaryApp';

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;
  String get currentUid => _auth.currentUser?.uid ?? '';
  String get currentEmail => _auth.currentUser?.email ?? '';

  Future<User> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    final user = cred.user;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-not-found', message: 'Usuario no encontrado');
    }
    return user;
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.setLanguageCode('es');
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() => _auth.signOut();

  /// Reautentica con la contraseña actual (temporal) y establece la nueva.
  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw FirebaseAuthException(code: 'no-current-user', message: 'No hay sesión activa');
    }
    final credential = EmailAuthProvider.credential(email: user.email!, password: currentPassword);
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  /// Crea una cuenta en Firebase Auth usando una instancia SECUNDARIA de FirebaseApp,
  /// de modo que la sesión del administrador en la instancia principal NO se cierra.
  Future<String> createUserWithSecondaryApp({required String email, required String password}) async {
    FirebaseApp secondary;
    try {
      secondary = Firebase.app(_secondaryAppName);
    } catch (_) {
      secondary = await Firebase.initializeApp(name: _secondaryAppName, options: Firebase.app().options);
    }
    final secondaryAuth = FirebaseAuth.instanceFor(app: secondary);
    try {
      final cred = await secondaryAuth.createUserWithEmailAndPassword(email: email.trim(), password: password);
      final uid = cred.user?.uid;
      if (uid == null) {
        throw FirebaseAuthException(code: 'unknown', message: 'No se obtuvo el UID del nuevo usuario');
      }
      await secondaryAuth.signOut();
      return uid;
    } finally {
      await secondary.delete();
    }
  }

  /// Para datos de demostración: crea la cuenta o, si ya existe, obtiene su UID
  /// iniciando sesión en la instancia secundaria con la contraseña demo.
  Future<String> getOrCreateUserWithSecondaryApp({required String email, required String password}) async {
    try {
      return await createUserWithSecondaryApp(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      if (e.code != 'email-already-in-use') rethrow;
    }
    FirebaseApp secondary;
    try {
      secondary = Firebase.app(_secondaryAppName);
    } catch (_) {
      secondary = await Firebase.initializeApp(name: _secondaryAppName, options: Firebase.app().options);
    }
    final secondaryAuth = FirebaseAuth.instanceFor(app: secondary);
    try {
      final cred = await secondaryAuth.signInWithEmailAndPassword(email: email.trim(), password: password);
      final uid = cred.user?.uid;
      if (uid == null) {
        throw FirebaseAuthException(code: 'unknown', message: 'No se obtuvo el UID de $email');
      }
      await secondaryAuth.signOut();
      return uid;
    } finally {
      await secondary.delete();
    }
  }

  static String mapError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'El correo no es válido.';
        case 'user-disabled':
          return 'Esta cuenta está deshabilitada.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Correo o contraseña incorrectos.';
        case 'email-already-in-use':
          return 'Ese correo ya está registrado en el sistema.';
        case 'weak-password':
          return 'La contraseña es demasiado débil (mínimo 6 caracteres).';
        case 'too-many-requests':
          return 'Demasiados intentos. Espera unos minutos e intenta de nuevo.';
        case 'network-request-failed':
          return 'Sin conexión a internet.';
        case 'requires-recent-login':
          return 'Por seguridad vuelve a iniciar sesión e inténtalo de nuevo.';
        default:
          return e.message ?? 'Error de autenticación (${e.code}).';
      }
    }
    return 'Ocurrió un error inesperado: $e';
  }
}
