import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import 'model_utils.dart';

class TramiteEstatus {
  TramiteEstatus._();
  static const recibido = 'recibido';
  static const enRevision = 'en_revision';
  static const listo = 'listo';
  static const rechazado = 'rechazado';

  static const todos = [recibido, enRevision, listo, rechazado];

  static String label(String s) {
    switch (s) {
      case enRevision:
        return 'En revisión';
      case listo:
        return 'Listo para entrega';
      case rechazado:
        return 'Rechazado';
      default:
        return 'Recibido';
    }
  }

  static Color color(String s) {
    switch (s) {
      case enRevision:
        return AppColors.pendiente;
      case listo:
        return AppColors.exito;
      case rechazado:
        return AppColors.emergencia;
      default:
        return AppColors.grisMedio;
    }
  }
}

class TramiteModel {
  final String id;
  final String ownerUid;
  final String ownerEmail;
  final String folio;
  final String tipo;
  final String dependencia;
  final String estatus;
  final String observaciones;
  final DateTime? fechaSolicitud;
  final DateTime? updatedAt;

  const TramiteModel({
    this.id = '',
    required this.ownerUid,
    required this.ownerEmail,
    required this.folio,
    required this.tipo,
    required this.dependencia,
    this.estatus = TramiteEstatus.recibido,
    this.observaciones = '',
    this.fechaSolicitud,
    this.updatedAt,
  });

  factory TramiteModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return TramiteModel(
      id: doc.id,
      ownerUid: toStr(d['ownerUid']),
      ownerEmail: toStr(d['ownerEmail']),
      folio: toStr(d['folio']),
      tipo: toStr(d['tipo']),
      dependencia: toStr(d['dependencia']),
      estatus: toStr(d['estatus']).isEmpty ? TramiteEstatus.recibido : toStr(d['estatus']),
      observaciones: toStr(d['observaciones']),
      fechaSolicitud: toDate(d['fechaSolicitud']),
      updatedAt: toDate(d['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'ownerUid': ownerUid,
        'ownerEmail': ownerEmail.toLowerCase(),
        'folio': folio,
        'tipo': tipo,
        'dependencia': dependencia,
        'estatus': estatus,
        'observaciones': observaciones,
        'fechaSolicitud': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
