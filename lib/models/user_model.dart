import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';
import 'model_utils.dart';

class UserModel {
  final String uid;
  final String email;
  final String nombre;
  final String telefono;
  final String role;
  final bool mustChangePassword;
  final bool activo;
  final DateTime? createdAt;

  const UserModel({
    required this.uid,
    required this.email,
    required this.nombre,
    this.telefono = '',
    required this.role,
    this.mustChangePassword = false,
    this.activo = true,
    this.createdAt,
  });

  bool get isAdmin => role == AppConstants.roleAdmin;
  bool get isSupervisor => role == AppConstants.roleSupervisor;

  String get roleLabel {
    switch (role) {
      case AppConstants.roleAdmin:
        return 'Administrador';
      case AppConstants.roleSupervisor:
        return 'Supervisor';
      default:
        return 'Ciudadano';
    }
  }

  factory UserModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return UserModel(
      uid: doc.id,
      email: toStr(d['email']),
      nombre: toStr(d['nombre']),
      telefono: toStr(d['telefono']),
      role: toStr(d['role']).isEmpty ? AppConstants.roleCiudadano : toStr(d['role']),
      mustChangePassword: d['mustChangePassword'] == true,
      activo: d['activo'] != false,
      createdAt: toDate(d['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'email': email.toLowerCase(),
        'nombre': nombre,
        'telefono': telefono,
        'role': role,
        'mustChangePassword': mustChangePassword,
        'activo': activo,
        'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      };

  UserModel copyWith({bool? mustChangePassword}) => UserModel(
        uid: uid,
        email: email,
        nombre: nombre,
        telefono: telefono,
        role: role,
        mustChangePassword: mustChangePassword ?? this.mustChangePassword,
        activo: activo,
        createdAt: createdAt,
      );
}
