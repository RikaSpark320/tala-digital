import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_utils.dart';

class NoticiaTipo {
  NoticiaTipo._();
  static const noticia = 'noticia';
  static const presidencia = 'presidencia';

  static String label(String t) => t == presidencia ? 'Mensaje de Presidencia' : 'Noticia oficial';
}

class NoticiaComunicado {
  final String id;
  final String titulo;
  final String contenido;
  final String tipo;
  final String imagenUrl;
  final String autor;
  final DateTime? fecha;

  const NoticiaComunicado({
    this.id = '',
    required this.titulo,
    required this.contenido,
    required this.tipo,
    this.imagenUrl = '',
    this.autor = '',
    this.fecha,
  });

  factory NoticiaComunicado.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return NoticiaComunicado(
      id: doc.id,
      titulo: toStr(d['titulo']),
      contenido: toStr(d['contenido']),
      tipo: toStr(d['tipo']).isEmpty ? NoticiaTipo.noticia : toStr(d['tipo']),
      imagenUrl: toStr(d['imagenUrl']),
      autor: toStr(d['autor']),
      fecha: toDate(d['fecha']),
    );
  }

  Map<String, dynamic> toMap() => {
        'titulo': titulo,
        'contenido': contenido,
        'tipo': tipo,
        'imagenUrl': imagenUrl,
        'autor': autor,
        'fecha': FieldValue.serverTimestamp(),
      };
}
