import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/utils.dart';
import '../../models/dependencia_model.dart';
import '../../viewmodels/dependencias_viewmodel.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/encargado_avatar.dart';

class DependenciasAdminView extends StatefulWidget {
  const DependenciasAdminView({super.key});

  @override
  State<DependenciasAdminView> createState() => _DependenciasAdminViewState();
}

class _DependenciasAdminViewState extends State<DependenciasAdminView> {
  late final Stream<List<DependenciaModel>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<DependenciasViewModel>().dependencias;
  }

  Future<void> _eliminar(DependenciaModel d) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar dependencia'),
        content: Text('¿Eliminar la ficha de "${d.nombre}"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final err = await context.read<DependenciasViewModel>().eliminar(d);
    if (!mounted) return;
    AppUtils.snack(context, err ?? 'Dependencia eliminada', error: err != null);
  }

  Future<void> _cargarBase() async {
    final err = await context.read<DependenciasViewModel>().cargarDependenciasBase();
    if (!mounted) return;
    AppUtils.snack(context, err ?? 'Dependencias base cargadas', error: err != null, exito: err == null);
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<DependenciasViewModel>().saving;
    return Scaffold(
      appBar: AppBar(title: const Text('Dependencias de Gobierno')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.adminDependenciaForm),
        icon: const Icon(Icons.add),
        label: const Text('Nueva'),
      ),
      body: StreamBuilder<List<DependenciaModel>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) return ErrorState(error: snap.error);
          if (!snap.hasData) return const LoadingState();
          final list = snap.data!;
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.apartment_outlined,
              message: 'No hay dependencias registradas.\nPuedes cargar las 5 dependencias base para la demostración.',
              action: SizedBox(
                width: 260,
                child: OutlinedButton.icon(
                  onPressed: saving ? null : _cargarBase,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Cargar dependencias base'),
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final d = list[i];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  leading: EncargadoAvatar(nombre: d.encargadoNombre, url: d.encargadoFotoUrl, radius: 24),
                  title: Text(d.nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${d.encargadoNombre} · ${d.encargadoCargo}\n${d.horario}'),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') {
                        Navigator.pushNamed(context, AppRoutes.adminDependenciaForm, arguments: d);
                      } else {
                        _eliminar(d);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit), title: Text('Editar'))),
                      PopupMenuItem(
                        value: 'delete',
                        child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Eliminar')),
                      ),
                    ],
                  ),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.adminDependenciaForm, arguments: d),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
