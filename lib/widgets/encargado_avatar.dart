import 'dart:io';

import 'package:flutter/material.dart';

/// Avatar circular para la persona encargada de un área.
/// Admite un archivo local recién seleccionado, una URL de Storage o iniciales.
class EncargadoAvatar extends StatelessWidget {
  const EncargadoAvatar({
    super.key,
    required this.nombre,
    this.url = '',
    this.localFile,
    this.radius = 28,
  });

  final String nombre;
  final String url;
  final File? localFile;
  final double radius;

  String get _iniciales {
    final partes = nombre.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (partes.isEmpty) return '?';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return (partes[0][0] + partes[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget fallback() => CircleAvatar(
          radius: radius,
          backgroundColor: scheme.primaryContainer,
          child: Text(
            _iniciales,
            style: TextStyle(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
              fontSize: radius * 0.7,
            ),
          ),
        );

    Widget image;
    if (localFile != null) {
      image = Image.file(localFile!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback());
    } else if (url.isNotEmpty) {
      image = Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback());
    } else {
      return _ring(scheme, fallback());
    }
    return _ring(
      scheme,
      ClipOval(child: SizedBox(width: radius * 2, height: radius * 2, child: image)),
    );
  }

  Widget _ring(ColorScheme scheme, Widget child) => Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: scheme.primary, width: 2)),
        child: child,
      );
}
