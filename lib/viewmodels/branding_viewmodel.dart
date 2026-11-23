import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/audit_log_model.dart';
import '../models/institucional_config_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

/// Mantiene en memoria las URLs de logotipos institucionales (escucha en tiempo real).
class BrandingViewModel extends ChangeNotifier {
  BrandingViewModel(this._fs, this._storage, this._auth) {
    _sub = _fs.configInstitucional().listen(
      (cfg) {
        _config = cfg;
        notifyListeners();
      },
      onError: (Object e) => debugPrint('Branding stream error: $e'),
    );
  }

  final FirestoreService _fs;
  final StorageService _storage;
  final AuthService _auth;
  StreamSubscription<InstitucionalConfigModel>? _sub;

  InstitucionalConfigModel _config = InstitucionalConfigModel.empty;
  LogoType? _uploading;

  InstitucionalConfigModel get config => _config;
  LogoType? get uploading => _uploading;

  String urlFor(LogoType t) => _config.urlFor(t);

  Future<String?> uploadLogo(LogoType type, File file) async {
    if (!file.path.toLowerCase().endsWith('.png')) {
      return 'El archivo debe ser una imagen PNG.';
    }
    _uploading = type;
    notifyListeners();
    try {
      final url = await _storage.uploadBranding(file, type);
      await _fs.updateLogoUrl(type, url, _auth.currentEmail);
      await _fs.addAuditLog(AuditLog(
        accion: 'ACTUALIZAR_LOGOTIPO',
        detalle: 'Se actualizó "${type.label}"',
        adminUid: _auth.currentUid,
        adminEmail: _auth.currentEmail,
      ));
      return null;
    } catch (e) {
      return 'No se pudo subir el logotipo: $e';
    } finally {
      _uploading = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
