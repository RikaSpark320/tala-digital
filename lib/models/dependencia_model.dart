import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_utils.dart';

class DependenciaModel {
  final String id;
  final String nombre;
  final String descripcion;
  final String horario;
  final List<String> servicios;
  final String telefono;
  final String ubicacion;
  final String encargadoNombre;
  final String encargadoCargo;
  final String encargadoFotoUrl;
  final DateTime? updatedAt;

  const DependenciaModel({
    this.id = '',
    required this.nombre,
    required this.descripcion,
    required this.horario,
    required this.servicios,
    required this.telefono,
    required this.ubicacion,
    required this.encargadoNombre,
    required this.encargadoCargo,
    this.encargadoFotoUrl = '',
    this.updatedAt,
  });

  factory DependenciaModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return DependenciaModel(
      id: doc.id,
      nombre: toStr(d['nombre']),
      descripcion: toStr(d['descripcion']),
      horario: toStr(d['horario']),
      servicios: toStrList(d['servicios']),
      telefono: toStr(d['telefono']),
      ubicacion: toStr(d['ubicacion']),
      encargadoNombre: toStr(d['encargadoNombre']),
      encargadoCargo: toStr(d['encargadoCargo']),
      encargadoFotoUrl: toStr(d['encargadoFotoUrl']),
      updatedAt: toDate(d['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'nombre': nombre,
        'descripcion': descripcion,
        'horario': horario,
        'servicios': servicios,
        'telefono': telefono,
        'ubicacion': ubicacion,
        'encargadoNombre': encargadoNombre,
        'encargadoCargo': encargadoCargo,
        'encargadoFotoUrl': encargadoFotoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  DependenciaModel copyWith({String? id, String? encargadoFotoUrl}) => DependenciaModel(
        id: id ?? this.id,
        nombre: nombre,
        descripcion: descripcion,
        horario: horario,
        servicios: servicios,
        telefono: telefono,
        ubicacion: ubicacion,
        encargadoNombre: encargadoNombre,
        encargadoCargo: encargadoCargo,
        encargadoFotoUrl: encargadoFotoUrl ?? this.encargadoFotoUrl,
        updatedAt: updatedAt,
      );
}
