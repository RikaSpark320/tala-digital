import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_utils.dart';

class PredioCatastral {
  final String id;
  final String ownerUid;
  final String ownerEmail;
  final String claveCatastral;
  final String direccion;
  final String coloniaLocalidad;
  final double superficie; // m²
  final double adeudoBase;
  final double recargos;
  final String periodos; // ej. "2025-2026" o "4 bimestres"
  final bool pagado;
  final DateTime? fechaPago;
  final String referenciaPago;

  const PredioCatastral({
    this.id = '',
    required this.ownerUid,
    required this.ownerEmail,
    required this.claveCatastral,
    required this.direccion,
    required this.coloniaLocalidad,
    required this.superficie,
    required this.adeudoBase,
    required this.recargos,
    required this.periodos,
    this.pagado = false,
    this.fechaPago,
    this.referenciaPago = '',
  });

  double get total => adeudoBase + recargos;

  factory PredioCatastral.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return PredioCatastral(
      id: doc.id,
      ownerUid: toStr(d['ownerUid']),
      ownerEmail: toStr(d['ownerEmail']),
      claveCatastral: toStr(d['claveCatastral']),
      direccion: toStr(d['direccion']),
      coloniaLocalidad: toStr(d['coloniaLocalidad']),
      superficie: toDouble(d['superficie']),
      adeudoBase: toDouble(d['adeudoBase']),
      recargos: toDouble(d['recargos']),
      periodos: toStr(d['periodos']),
      pagado: d['pagado'] == true,
      fechaPago: toDate(d['fechaPago']),
      referenciaPago: toStr(d['referenciaPago']),
    );
  }

  Map<String, dynamic> toMap() => {
        'ownerUid': ownerUid,
        'ownerEmail': ownerEmail.toLowerCase(),
        'claveCatastral': claveCatastral,
        'direccion': direccion,
        'coloniaLocalidad': coloniaLocalidad,
        'superficie': superficie,
        'adeudoBase': adeudoBase,
        'recargos': recargos,
        'periodos': periodos,
        'pagado': pagado,
        'fechaPago': fechaPago != null ? Timestamp.fromDate(fechaPago!) : null,
        'referenciaPago': referenciaPago,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
