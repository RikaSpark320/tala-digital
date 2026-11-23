import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/utils.dart';
import '../../models/dependencia_model.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/encargado_avatar.dart';

class DependenciaDetalleView extends StatelessWidget {
  const DependenciaDetalleView({super.key, required this.dependencia});
  final DependenciaModel dependencia;

  @override
  Widget build(BuildContext context) {
    final d = dependencia;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(d.nombre)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Hero(
                    tag: 'enc_${d.id}',
                    child: EncargadoAvatar(nombre: d.encargadoNombre, url: d.encargadoFotoUrl, radius: 60),
                  ),
                  const SizedBox(height: 12),
                  Text(d.encargadoNombre,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  Text(d.encargadoCargo, textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          ),
          if (d.descripcion.isNotEmpty) ...[
            const SectionTitle('Acerca del área'),
            Text(d.descripcion),
          ],
          const SectionTitle('Atención'),
          Card(
            child: Column(
              children: [
                ListTile(leading: const Icon(Icons.schedule), title: const Text('Horario'), subtitle: Text(d.horario)),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text('Teléfono'),
                  subtitle: Text(d.telefono.isEmpty ? '—' : d.telefono),
                  trailing: d.telefono.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Copiar',
                          icon: const Icon(Icons.copy),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: d.telefono));
                            AppUtils.snack(context, 'Teléfono copiado');
                          },
                        ),
                ),
                ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: const Text('Ubicación'),
                  subtitle: Text(d.ubicacion.isEmpty ? '—' : d.ubicacion),
                ),
              ],
            ),
          ),
          const SectionTitle('Servicios disponibles'),
          if (d.servicios.isEmpty)
            const Text('Sin servicios registrados.')
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: d.servicios
                  .map((s) => Chip(
                        avatar: Icon(Icons.check_circle_outline, size: 18, color: scheme.primary),
                        label: Text(s),
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }
}
