import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/reporte_ciudadano.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class ReportesViewModel extends ChangeNotifier {
  ReportesViewModel(this._fs, this._storage, this._auth);

  final FirestoreService _fs;
  final StorageService _storage;
  final AuthService _auth;

  bool _saving = false;
  bool get saving => _saving;

  Stream<List<ReporteCiudadano>> get misReportes => _fs.reportesDeUsuario(_auth.currentUid);

  void _setSaving(bool v) {
    _saving = v;
    notifyListeners();
  }

  Future<String?> crear({
    required String categoria,
    required String titulo,
    required String descripcion,
    required String ubicacion,
    File? foto,
  }) async {
    _setSaving(true);
    try {
      var url = '';
      if (foto != null) url = await _storage.uploadReporte(foto, _auth.currentUid);
      await _fs.createReporte(ReporteCiudadano(
        ownerUid: _auth.currentUid,
        ownerEmail: _auth.currentEmail,
        categoria: categoria,
        titulo: titulo.trim(),
        descripcion: descripcion.trim(),
        ubicacion: ubicacion.trim(),
        fotoUrl: url,
      ));
      return null;
    } catch (e) {
      return 'No se pudo enviar el reporte: $e';
    } finally {
      _setSaving(false);
    }
  }

  Future<String?> editar({
    required ReporteCiudadano original,
    required String categoria,
    required String titulo,
    required String descripcion,
    required String ubicacion,
    File? nuevaFoto,
  }) async {
    if (!original.editable) return 'Solo se pueden editar reportes pendientes';
    _setSaving(true);
    try {
      var url = original.fotoUrl;
      if (nuevaFoto != null) url = await _storage.uploadReporte(nuevaFoto, _auth.currentUid);
      await _fs.updateReporteCiudadano(original.id, {
        'categoria': categoria,
        'titulo': titulo.trim(),
        'descripcion': descripcion.trim(),
        'ubicacion': ubicacion.trim(),
        'fotoUrl': url,
      });
      return null;
    } catch (e) {
      return 'No se pudo actualizar el reporte: $e';
    } finally {
      _setSaving(false);
    }
  }

  Future<String?> cancelar(ReporteCiudadano r) async {
    if (!r.editable) return 'Solo se pueden cancelar reportes pendientes';
    try {
      await _fs.updateReporteCiudadano(r.id, {'estatus': ReporteEstatus.cancelado});
      return null;
    } catch (e) {
      return 'No se pudo cancelar: $e';
    }
  }
}
