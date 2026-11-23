import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import 'model_utils.dart';

class ReporteEstatus {
  ReporteEstatus._();
  static const pendiente = 'pendiente';
  static const enProceso = 'en_proceso';
  static const resuelto = 'resuelto';
  static const cancelado = 'cancelado';

  static const gestionables = [pendiente, enProceso, resuelto];

  static String label(String s) {
    switch (s) {
      case enProceso:
        return 'En proceso';
      case resuelto:
        return 'Resuelto';
      case cancelado:
        return 'Cancelado';
      default:
        return 'Pendiente';
    }
  }

  static Color color(String s) {
    switch (s) {
      case enProceso:
        return AppColors.grisMedio;
      case resuelto:
        return AppColors.exito;
      case cancelado:
        return Colors.grey;
      default:
        return AppColors.pendiente;
    }
  }
}

class ReporteCiudadano {
  final String id;
  final String ownerUid;
  final String ownerEmail;
  final String categoria;
  final String titulo;
  final String descripcion;
  final String ubicacion;
  final String fotoUrl;
  final String estatus;
  final String comentarioAdmin;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ReporteCiudadano({
    this.id = '',
    required this.ownerUid,
    required this.ownerEmail,
    required this.categoria,
    required this.titulo,
    required this.descripcion,
    required this.ubicacion,
    this.fotoUrl = '',
    this.estatus = ReporteEstatus.pendiente,
    this.comentarioAdmin = '',
    this.createdAt,
    this.updatedAt,
  });

  bool get editable => estatus == ReporteEstatus.pendiente;

  factory ReporteCiudadano.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return ReporteCiudadano(
      id: doc.id,
      ownerUid: toStr(d['ownerUid']),
      ownerEmail: toStr(d['ownerEmail']),
      categoria: toStr(d['categoria']),
      titulo: toStr(d['titulo']),
      descripcion: toStr(d['descripcion']),
      ubicacion: toStr(d['ubicacion']),
      fotoUrl: toStr(d['fotoUrl']),
      estatus: toStr(d['estatus']).isEmpty ? ReporteEstatus.pendiente : toStr(d['estatus']),
      comentarioAdmin: toStr(d['comentarioAdmin']),
      createdAt: toDate(d['createdAt']),
      updatedAt: toDate(d['updatedAt']),
    );
  }

  Map<String, dynamic> toCreateMap() => {
        'ownerUid': ownerUid,
        'ownerEmail': ownerEmail,
        'categoria': categoria,
        'titulo': titulo,
        'descripcion': descripcion,
        'ubicacion': ubicacion,
        'fotoUrl': fotoUrl,
        'estatus': ReporteEstatus.pendiente,
        'comentarioAdmin': '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
