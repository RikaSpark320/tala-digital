import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_utils.dart';

class AlertaSeguridad {
  final bool activa;
  final String titulo;
  final String mensaje;
  final String nivel; // Preventiva | Alta | Emergencia
  final DateTime? updatedAt;

  const AlertaSeguridad({
    required this.activa,
    required this.titulo,
    required this.mensaje,
    required this.nivel,
    this.updatedAt,
  });

  static const inactiva = AlertaSeguridad(activa: false, titulo: '', mensaje: '', nivel: 'Preventiva');

  /// Llave única para no repetir el pop-up de la misma alerta.
  String get key => '${updatedAt?.millisecondsSinceEpoch ?? 0}_$titulo';

  factory AlertaSeguridad.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    if (!doc.exists) return inactiva;
    final d = doc.data() ?? <String, dynamic>{};
    return AlertaSeguridad(
      activa: d['activa'] == true,
      titulo: toStr(d['titulo']),
      mensaje: toStr(d['mensaje']),
      nivel: toStr(d['nivel']).isEmpty ? 'Preventiva' : toStr(d['nivel']),
      updatedAt: toDate(d['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'activa': activa,
        'titulo': titulo,
        'mensaje': mensaje,
        'nivel': nivel,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
