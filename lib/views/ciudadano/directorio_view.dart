import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../models/dependencia_model.dart';
import '../../viewmodels/dependencias_viewmodel.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/encargado_avatar.dart';

class DirectorioView extends StatefulWidget {
  const DirectorioView({super.key});

  @override
  State<DirectorioView> createState() => _DirectorioViewState();
}

class _DirectorioViewState extends State<DirectorioView> {
  late final Stream<List<DependenciaModel>> _stream;
  String _q = '';

  @override
  void initState() {
    super.initState();
    _stream = context.read<DependenciasViewModel>().dependencias;
  }

  bool _match(DependenciaModel d) {
    final q = _q.toLowerCase();
    return q.isEmpty ||
        d.nombre.toLowerCase().contains(q) ||
        d.encargadoNombre.toLowerCase().contains(q) ||
        d.servicios.any((s) => s.toLowerCase().contains(q));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Buscar dependencia, encargado o servicio',
            ),
            onChanged: (v) => setState(() => _q = v),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<DependenciaModel>>(
            stream: _stream,
            builder: (context, snap) {
              if (snap.hasError) return ErrorState(error: snap.error);
              if (!snap.hasData) return const LoadingState();
              final list = snap.data!.where(_match).toList();
              if (list.isEmpty) {
                return const EmptyState(icon: Icons.apartment_outlined, message: 'No se encontraron dependencias.');
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final d = list[i];
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Navigator.pushNamed(context, AppRoutes.dependenciaDetalle, arguments: d),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Hero(
                              tag: 'enc_${d.id}',
                              child: EncargadoAvatar(nombre: d.encargadoNombre, url: d.encargadoFotoUrl, radius: 30),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(d.nombre, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                  Text('${d.encargadoNombre} · ${d.encargadoCargo}',
                                      maxLines: 1, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(Icons.schedule, size: 14, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          d.horario,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
