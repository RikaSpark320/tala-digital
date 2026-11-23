import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_utils.dart';

/// Contrato de Agua Potable de Tala. El ID del documento es el número de contrato.
class ContratoAgua {
  final String numeroContrato;
  final String titular;
  final String ownerEmail;
  final String direccion;
  final double adeudo;
  final String periodos;
  final bool pagado;
  final DateTime? fechaPago;
  final String referenciaPago;

  const ContratoAgua({
    required this.numeroContrato,
    required this.titular,
    this.ownerEmail = '',
    required this.direccion,
    required this.adeudo,
    required this.periodos,
    this.pagado = false,
    this.fechaPago,
    this.referenciaPago = '',
  });

  factory ContratoAgua.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return ContratoAgua(
      numeroContrato: doc.id,
      titular: toStr(d['titular']),
      ownerEmail: toStr(d['ownerEmail']),
      direccion: toStr(d['direccion']),
      adeudo: toDouble(d['adeudo']),
      periodos: toStr(d['periodos']),
      pagado: d['pagado'] == true,
      fechaPago: toDate(d['fechaPago']),
      referenciaPago: toStr(d['referenciaPago']),
    );
  }

  Map<String, dynamic> toMap() => {
        'titular': titular,
        'ownerEmail': ownerEmail.toLowerCase(),
        'direccion': direccion,
        'adeudo': adeudo,
        'periodos': periodos,
        'pagado': pagado,
        'fechaPago': null,
        'referenciaPago': '',
        'createdAt': FieldValue.serverTimestamp(),
      };
}
