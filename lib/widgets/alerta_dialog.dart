import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/alerta_seguridad.dart';

/// Pop-up de alta prioridad para alertas de Protección Civil / Seguridad Pública.
Future<void> showAlertaSeguridadDialog(BuildContext context, AlertaSeguridad alerta) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.warning_amber_rounded, color: AppColors.emergencia, size: 48),
      title: Text(
        alerta.titulo.isEmpty ? 'Alerta de Seguridad' : alerta.titulo,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: AppColors.emergencia, borderRadius: BorderRadius.circular(20)),
            child: Text(
              'NIVEL: ${alerta.nivel.toUpperCase()}',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ),
          const SizedBox(height: 12),
          Text(alerta.mensaje, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text(
            'Protección Civil y Seguridad Pública de Tala\nEmergencias: 911',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Theme.of(ctx).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.emergencia, foregroundColor: Colors.white),
          onPressed: () => Navigator.pop(ctx),
          child: const Text('ENTENDIDO'),
        ),
      ],
    ),
  );
}

/// Banner compacto para mostrar una alerta activa dentro del Dashboard.
class AlertaBanner extends StatelessWidget {
  const AlertaBanner({super.key, required this.alerta, this.onTap});
  final AlertaSeguridad alerta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.emergencia,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${alerta.nivel.toUpperCase()} · ${alerta.titulo}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      alerta.mensaje,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
