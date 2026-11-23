import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_utils.dart';

class AuditLog {
  final String id;
  final String accion;
  final String detalle;
  final String adminUid;
  final String adminEmail;
  final DateTime? fecha;

  const AuditLog({
    this.id = '',
    required this.accion,
    required this.detalle,
    required this.adminUid,
    required this.adminEmail,
    this.fecha,
  });

  factory AuditLog.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return AuditLog(
      id: doc.id,
      accion: toStr(d['accion']),
      detalle: toStr(d['detalle']),
      adminUid: toStr(d['adminUid']),
      adminEmail: toStr(d['adminEmail']),
      fecha: toDate(d['fecha']),
    );
  }

  Map<String, dynamic> toMap() => {
        'accion': accion,
        'detalle': detalle,
        'adminUid': adminUid,
        'adminEmail': adminEmail,
        'fecha': FieldValue.serverTimestamp(),
      };
}
