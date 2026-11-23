import 'dart:io';

import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../core/utils.dart';
import '../models/alerta_seguridad.dart';
import '../models/audit_log_model.dart';
import '../models/contrato_agua_model.dart';
import '../models/noticia_comunicado.dart';
import '../models/predio_catastral.dart';
import '../models/reporte_ciudadano.dart';
import '../models/tramite_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/seed_service.dart';
import '../services/storage_service.dart';

class AltaResult {
  final String? error;
  final String email;
  final String password;
  const AltaResult({this.error, this.email = '', this.password = ''});
}

class AdminViewModel extends ChangeNotifier {
  AdminViewModel(this._fs, this._auth, this._storage) : _seed = SeedService(_auth);

  final FirestoreService _fs;
  final AuthService _auth;
  final StorageService _storage;
  final SeedService _seed;

  bool _busy = false;
  bool get busy => _busy;

  void _setBusy(bool v) {
    _busy = v;
    notifyListeners();
  }

  Future<void> _audit(String accion, String detalle) => _fs.addAuditLog(AuditLog(
        accion: accion,
        detalle: detalle,
        adminUid: _auth.currentUid,
        adminEmail: _auth.currentEmail,
      ));

  // ---------------- Streams
  Stream<List<UserModel>> get ciudadanos => _fs.ciudadanos();
  Stream<List<UserModel>> usuariosPorRol(String role) => _fs.usuariosPorRol(role);
  Stream<List<PredioCatastral>> get predios => _fs.todosLosPredios();
  Stream<List<ReporteCiudadano>> get reportes => _fs.todosLosReportes();
  Stream<List<NoticiaComunicado>> get noticias => _fs.noticias();
  Stream<AlertaSeguridad> get alerta => _fs.alertaActual();
  Stream<List<TramiteModel>> get tramites => _fs.todosLosTramites();
  Stream<List<ContratoAgua>> get contratosAgua => _fs.contratosAgua();
  Stream<List<AuditLog>> get auditLogs => _fs.auditLogs();

  // ---------------- Alta de ciudadanos (correo único)
  Future<AltaResult> altaCiudadano({
    required String nombre,
    required String email,
    required String telefono,
    required String passwordTemporal,
    String role = AppConstants.roleCiudadano,
  }) async {
    final correo = email.trim().toLowerCase();
    final rolValido = role == AppConstants.roleSupervisor ? AppConstants.roleSupervisor : AppConstants.roleCiudadano;
    _setBusy(true);
    try {
      if (await _fs.emailExists(correo)) {
        return const AltaResult(error: 'Ya existe un usuario registrado con ese correo.');
      }
      final uid = await _auth.createUserWithSecondaryApp(email: correo, password: passwordTemporal);
      await _fs.createUserProfile(UserModel(
        uid: uid,
        email: correo,
        nombre: nombre.trim(),
        telefono: telefono.trim(),
        role: rolValido,
        mustChangePassword: true,
      ));
      await _audit(
        rolValido == AppConstants.roleSupervisor ? 'ALTA_SUPERVISOR' : 'ALTA_CIUDADANO',
        'Alta de $nombre <$correo> (uid: $uid)',
      );
      return AltaResult(email: correo, password: passwordTemporal);
    } catch (e) {
      return AltaResult(error: AuthService.mapError(e));
    } finally {
      _setBusy(false);
    }
  }

  // ---------------- Predios
  Future<String?> asignarPredio({
    required String emailTitular,
    required String claveCatastral,
    required String direccion,
    required String coloniaLocalidad,
    required double superficie,
    required double adeudoBase,
    required double recargos,
    required String periodos,
  }) async {
    _setBusy(true);
    try {
      final titular = await _fs.findUserByEmail(emailTitular);
      if (titular == null) return 'No existe un ciudadano con el correo $emailTitular';
      await _fs.addPredio(PredioCatastral(
        ownerUid: titular.uid,
        ownerEmail: titular.email,
        claveCatastral: claveCatastral.trim().toUpperCase(),
        direccion: direccion.trim(),
        coloniaLocalidad: coloniaLocalidad.trim(),
        superficie: superficie,
        adeudoBase: adeudoBase,
        recargos: recargos,
        periodos: periodos.trim(),
      ));
      await _audit('ASIGNAR_PREDIO', 'Predio $claveCatastral asignado a ${titular.email}');
      return null;
    } catch (e) {
      return 'No se pudo asignar el predio: $e';
    } finally {
      _setBusy(false);
    }
  }

  Future<String?> eliminarPredio(PredioCatastral p) async {
    try {
      await _fs.deletePredio(p.id);
      await _audit('ELIMINAR_PREDIO', 'Predio ${p.claveCatastral} de ${p.ownerEmail}');
      return null;
    } catch (e) {
      return 'No se pudo eliminar: $e';
    }
  }

  // ---------------- Reportes
  Future<String?> cambiarEstatusReporte(ReporteCiudadano r, String estatus, String comentario) async {
    try {
      await _fs.updateReporteEstatusAdmin(r.id, estatus, comentario.trim());
      await _audit('ESTATUS_REPORTE', 'Reporte "${r.titulo}" -> ${ReporteEstatus.label(estatus)}');
      return null;
    } catch (e) {
      return 'No se pudo actualizar el reporte: $e';
    }
  }

  // ---------------- Alertas
  Future<String?> guardarAlerta(AlertaSeguridad a) async {
    _setBusy(true);
    try {
      await _fs.setAlerta(a);
      await _audit(
        a.activa ? 'ACTIVAR_ALERTA' : 'DESACTIVAR_ALERTA',
        '${a.nivel}: ${a.titulo}',
      );
      return null;
    } catch (e) {
      return 'No se pudo guardar la alerta: $e';
    } finally {
      _setBusy(false);
    }
  }

  // ---------------- Noticias / Mensajes de Presidencia
  Future<String?> publicarNoticia({
    required String titulo,
    required String contenido,
    required String tipo,
    File? imagen,
  }) async {
    _setBusy(true);
    try {
      var url = '';
      if (imagen != null) url = await _storage.uploadNoticia(imagen);
      await _fs.addNoticia(NoticiaComunicado(
        titulo: titulo.trim(),
        contenido: contenido.trim(),
        tipo: tipo,
        imagenUrl: url,
        autor: tipo == NoticiaTipo.presidencia ? 'Presidencia Municipal de Tala' : 'Comunicación Social',
      ));
      await _audit('PUBLICAR_COMUNICADO', '${NoticiaTipo.label(tipo)}: $titulo');
      return null;
    } catch (e) {
      return 'No se pudo publicar: $e';
    } finally {
      _setBusy(false);
    }
  }

  Future<String?> eliminarNoticia(NoticiaComunicado n) async {
    try {
      await _fs.deleteNoticia(n.id);
      await _audit('ELIMINAR_COMUNICADO', n.titulo);
      return null;
    } catch (e) {
      return 'No se pudo eliminar: $e';
    }
  }

  // ---------------- Agua potable
  Future<String?> registrarContratoAgua({
    required String numeroContrato,
    required String titular,
    required String emailTitular,
    required String direccion,
    required double adeudo,
    required String periodos,
  }) async {
    _setBusy(true);
    try {
      final existente = await _fs.getContratoAgua(numeroContrato);
      if (existente != null) return 'El contrato ${numeroContrato.toUpperCase()} ya existe';
      await _fs.saveContratoAgua(ContratoAgua(
        numeroContrato: numeroContrato.trim().toUpperCase(),
        titular: titular.trim(),
        ownerEmail: emailTitular.trim(),
        direccion: direccion.trim(),
        adeudo: adeudo,
        periodos: periodos.trim(),
      ));
      await _audit('ALTA_CONTRATO_AGUA', 'Contrato ${numeroContrato.toUpperCase()} - $titular');
      return null;
    } catch (e) {
      return 'No se pudo registrar el contrato: $e';
    } finally {
      _setBusy(false);
    }
  }

  Future<String?> eliminarContratoAgua(ContratoAgua c) async {
    try {
      await _fs.deleteContratoAgua(c.numeroContrato);
      await _audit('ELIMINAR_CONTRATO_AGUA', c.numeroContrato);
      return null;
    } catch (e) {
      return 'No se pudo eliminar: $e';
    }
  }

  // ---------------- Trámites
  Future<String?> registrarTramite({
    required String emailTitular,
    required String tipo,
    required String dependencia,
  }) async {
    _setBusy(true);
    try {
      final titular = await _fs.findUserByEmail(emailTitular);
      if (titular == null) return 'No existe un ciudadano con el correo $emailTitular';
      final folio = AppUtils.folio('TRA');
      await _fs.addTramite(TramiteModel(
        ownerUid: titular.uid,
        ownerEmail: titular.email,
        folio: folio,
        tipo: tipo,
        dependencia: dependencia,
      ));
      await _audit('ALTA_TRAMITE', '$folio ($tipo) para ${titular.email}');
      return null;
    } catch (e) {
      return 'No se pudo registrar el trámite: $e';
    } finally {
      _setBusy(false);
    }
  }

  Future<String?> cambiarEstatusTramite(TramiteModel t, String estatus, String observaciones) async {
    try {
      await _fs.updateTramiteEstatus(t.id, estatus, observaciones.trim());
      await _audit('ESTATUS_TRAMITE', '${t.folio} -> ${TramiteEstatus.label(estatus)}');
      return null;
    } catch (e) {
      return 'No se pudo actualizar: $e';
    }
  }

  // ---------------- Datos de demostración
  Future<String?> cargarDatosDemo() async {
    _setBusy(true);
    try {
      final r = await _seed.cargar();
      await _audit('CARGA_DATOS_DEMO', '${r.total} registros de demostración');
      return null;
    } catch (e) {
      return 'No se pudieron cargar los datos demo: ${AuthService.mapError(e)}';
    } finally {
      _setBusy(false);
    }
  }

  Future<String?> eliminarDatosDemo() async {
    _setBusy(true);
    try {
      final n = await _seed.eliminar();
      await _audit('ELIMINAR_DATOS_DEMO', '$n registros eliminados');
      return null;
    } catch (e) {
      return 'No se pudieron eliminar los datos demo: $e';
    } finally {
      _setBusy(false);
    }
  }
}
