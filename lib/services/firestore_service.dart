import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';
import '../models/alerta_seguridad.dart';
import '../models/audit_log_model.dart';
import '../models/contrato_agua_model.dart';
import '../models/dependencia_model.dart';
import '../models/institucional_config_model.dart';
import '../models/noticia_comunicado.dart';
import '../models/predio_catastral.dart';
import '../models/reporte_ciudadano.dart';
import '../models/tramite_model.dart';
import '../models/user_model.dart';

/// Acceso centralizado a Cloud Firestore.
/// Nota: los ordenamientos se hacen en el cliente para no requerir índices compuestos.
class FirestoreService {
  FirestoreService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String name) => _db.collection(name);

  int _desc(DateTime? a, DateTime? b) => (b ?? DateTime(2100)).compareTo(a ?? DateTime(2100));

  // ------------------------------------------------------------------ Usuarios
  Future<UserModel?> getUser(String uid) async {
    final doc = await _col(AppConstants.colUsers).doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromDoc(doc);
  }

  Future<UserModel?> findUserByEmail(String email) async {
    final q = await _col(AppConstants.colUsers).where('email', isEqualTo: email.trim().toLowerCase()).limit(1).get();
    if (q.docs.isEmpty) return null;
    return UserModel.fromDoc(q.docs.first);
  }

  Future<bool> emailExists(String email) async => (await findUserByEmail(email)) != null;

  Future<void> createUserProfile(UserModel user) => _col(AppConstants.colUsers).doc(user.uid).set(user.toMap());

  Future<void> markPasswordChanged(String uid) => _col(AppConstants.colUsers).doc(uid).update({
        'mustChangePassword': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Stream<List<UserModel>> ciudadanos() => usuariosPorRol(AppConstants.roleCiudadano);

  Stream<List<UserModel>> usuariosPorRol(String role) => _col(AppConstants.colUsers)
      .where('role', isEqualTo: role)
      .snapshots()
      .map((s) => s.docs.map(UserModel.fromDoc).toList()..sort((a, b) => _desc(a.createdAt, b.createdAt)));

  // ------------------------------------------------------------------ Predios
  Future<void> addPredio(PredioCatastral p) => _col(AppConstants.colPredios).add(p.toMap());

  Future<void> deletePredio(String id) => _col(AppConstants.colPredios).doc(id).delete();

  Stream<List<PredioCatastral>> prediosDeUsuario(String uid) => _col(AppConstants.colPredios)
      .where('ownerUid', isEqualTo: uid)
      .snapshots()
      .map((s) => s.docs.map(PredioCatastral.fromDoc).toList()
        ..sort((a, b) => a.claveCatastral.compareTo(b.claveCatastral)));

  Stream<List<PredioCatastral>> todosLosPredios() => _col(AppConstants.colPredios)
      .snapshots()
      .map((s) => s.docs.map(PredioCatastral.fromDoc).toList()
        ..sort((a, b) => a.claveCatastral.compareTo(b.claveCatastral)));

  Future<void> marcarPredioPagado(String id, String referencia) => _col(AppConstants.colPredios).doc(id).update({
        'pagado': true,
        'fechaPago': FieldValue.serverTimestamp(),
        'referenciaPago': referencia,
      });

  // ------------------------------------------------------------------ Agua potable
  Future<void> saveContratoAgua(ContratoAgua c) =>
      _col(AppConstants.colAgua).doc(c.numeroContrato.trim().toUpperCase()).set(c.toMap());

  Future<ContratoAgua?> getContratoAgua(String numero) async {
    final doc = await _col(AppConstants.colAgua).doc(numero.trim().toUpperCase()).get();
    if (!doc.exists) return null;
    return ContratoAgua.fromDoc(doc);
  }

  Stream<List<ContratoAgua>> contratosAgua() => _col(AppConstants.colAgua)
      .snapshots()
      .map((s) => s.docs.map(ContratoAgua.fromDoc).toList()
        ..sort((a, b) => a.numeroContrato.compareTo(b.numeroContrato)));

  Future<void> marcarAguaPagada(String numero, String referencia) =>
      _col(AppConstants.colAgua).doc(numero).update({
        'pagado': true,
        'fechaPago': FieldValue.serverTimestamp(),
        'referenciaPago': referencia,
      });

  Future<void> deleteContratoAgua(String numero) => _col(AppConstants.colAgua).doc(numero).delete();

  // ------------------------------------------------------------------ Trámites
  Future<void> addTramite(TramiteModel t) => _col(AppConstants.colTramites).add(t.toMap());

  Future<void> updateTramiteEstatus(String id, String estatus, String observaciones) =>
      _col(AppConstants.colTramites).doc(id).update({
        'estatus': estatus,
        'observaciones': observaciones,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Stream<List<TramiteModel>> tramitesDeUsuario(String uid) => _col(AppConstants.colTramites)
      .where('ownerUid', isEqualTo: uid)
      .snapshots()
      .map((s) => s.docs.map(TramiteModel.fromDoc).toList()
        ..sort((a, b) => _desc(a.fechaSolicitud, b.fechaSolicitud)));

  Stream<List<TramiteModel>> todosLosTramites() => _col(AppConstants.colTramites)
      .snapshots()
      .map((s) => s.docs.map(TramiteModel.fromDoc).toList()
        ..sort((a, b) => _desc(a.fechaSolicitud, b.fechaSolicitud)));

  // ------------------------------------------------------------------ Dependencias
  Stream<List<DependenciaModel>> dependencias() => _col(AppConstants.colDependencias)
      .snapshots()
      .map((s) => s.docs.map(DependenciaModel.fromDoc).toList()..sort((a, b) => a.nombre.compareTo(b.nombre)));

  String newDependenciaId() => _col(AppConstants.colDependencias).doc().id;

  Future<void> saveDependencia(DependenciaModel d) =>
      _col(AppConstants.colDependencias).doc(d.id).set(d.toMap(), SetOptions(merge: true));

  Future<void> deleteDependencia(String id) => _col(AppConstants.colDependencias).doc(id).delete();

  // ------------------------------------------------------------------ Configuración institucional
  Stream<InstitucionalConfigModel> configInstitucional() => _col(AppConstants.colConfig)
      .doc(AppConstants.docInstitucional)
      .snapshots()
      .map((d) => d.exists ? InstitucionalConfigModel.fromDoc(d) : InstitucionalConfigModel.empty);

  Future<void> updateLogoUrl(LogoType type, String url, String adminEmail) =>
      _col(AppConstants.colConfig).doc(AppConstants.docInstitucional).set({
        type.field: url,
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': adminEmail,
      }, SetOptions(merge: true));

  // ------------------------------------------------------------------ Reportes
  Future<void> createReporte(ReporteCiudadano r) => _col(AppConstants.colReportes).add(r.toCreateMap());

  Future<void> updateReporteCiudadano(String id, Map<String, dynamic> data) =>
      _col(AppConstants.colReportes).doc(id).update({...data, 'updatedAt': FieldValue.serverTimestamp()});

  Future<void> updateReporteEstatusAdmin(String id, String estatus, String comentario) =>
      _col(AppConstants.colReportes).doc(id).update({
        'estatus': estatus,
        'comentarioAdmin': comentario,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Stream<List<ReporteCiudadano>> reportesDeUsuario(String uid) => _col(AppConstants.colReportes)
      .where('ownerUid', isEqualTo: uid)
      .snapshots()
      .map((s) => s.docs.map(ReporteCiudadano.fromDoc).toList()..sort((a, b) => _desc(a.createdAt, b.createdAt)));

  Stream<List<ReporteCiudadano>> todosLosReportes() => _col(AppConstants.colReportes)
      .snapshots()
      .map((s) => s.docs.map(ReporteCiudadano.fromDoc).toList()..sort((a, b) => _desc(a.createdAt, b.createdAt)));

  // ------------------------------------------------------------------ Alertas
  Stream<AlertaSeguridad> alertaActual() => _col(AppConstants.colAlertas)
      .doc(AppConstants.docAlertaActual)
      .snapshots()
      .map(AlertaSeguridad.fromDoc);

  Future<void> setAlerta(AlertaSeguridad a) =>
      _col(AppConstants.colAlertas).doc(AppConstants.docAlertaActual).set(a.toMap());

  // ------------------------------------------------------------------ Noticias
  Stream<List<NoticiaComunicado>> noticias() => _col(AppConstants.colNoticias)
      .orderBy('fecha', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => s.docs.map(NoticiaComunicado.fromDoc).toList());

  Future<void> addNoticia(NoticiaComunicado n) => _col(AppConstants.colNoticias).add(n.toMap());

  Future<void> deleteNoticia(String id) => _col(AppConstants.colNoticias).doc(id).delete();

  // ------------------------------------------------------------------ Auditoría
  Future<void> addAuditLog(AuditLog log) => _col(AppConstants.colAudit).add(log.toMap());

  Stream<List<AuditLog>> auditLogs() => _col(AppConstants.colAudit)
      .orderBy('fecha', descending: true)
      .limit(200)
      .snapshots()
      .map((s) => s.docs.map(AuditLog.fromDoc).toList());
}
