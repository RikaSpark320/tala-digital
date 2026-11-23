import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/utils.dart';
import '../../models/reporte_ciudadano.dart';
import '../../viewmodels/reportes_viewmodel.dart';
import '../../widgets/common_widgets.dart';

class ReportesView extends StatefulWidget {
  const ReportesView({super.key});

  @override
  State<ReportesView> createState() => _ReportesViewState();
}

class _ReportesViewState extends State<ReportesView> {
  late final Stream<List<ReporteCiudadano>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<ReportesViewModel>().misReportes;
  }

  Future<void> _cancelar(ReporteCiudadano r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancelar reporte'),
        content: Text('¿Deseas cancelar el reporte "${r.titulo}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sí, cancelar')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final err = await context.read<ReportesViewModel>().cancelar(r);
    if (!mounted) return;
    AppUtils.snack(context, err ?? 'Reporte cancelado', error: err != null);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ReporteCiudadano>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) return ErrorState(error: snap.error);
        if (!snap.hasData) return const LoadingState();
        final list = snap.data!;
        if (list.isEmpty) {
          return const EmptyState(
            icon: Icons.add_a_photo_outlined,
            message: 'Aún no has enviado reportes.\nReporta baches, luminarias, fallas de agua o recolección.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: list.length,
          itemBuilder: (_, i) {
            final r = list[i];
            return Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (r.fotoUrl.isNotEmpty) AppNetworkImage(url: r.fotoUrl, height: 160),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(r.titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                            ),
                            StatusChip(label: ReporteEstatus.label(r.estatus), color: ReporteEstatus.color(r.estatus)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('${r.categoria} · ${AppUtils.fecha(r.createdAt, conHora: true)}',
                            style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Text(r.descripcion),
                        const SizedBox(height: 4),
                        InfoRow(label: 'Ubicación', value: r.ubicacion, icon: Icons.place_outlined),
                        if (r.comentarioAdmin.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text('Respuesta del Ayuntamiento: ${r.comentarioAdmin}'),
                          ),
                        if (r.editable) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => Navigator.pushNamed(context, AppRoutes.reporteForm, arguments: r),
                                  icon: const Icon(Icons.edit_outlined),
                                  label: const Text('Editar'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _cancelar(r),
                                  icon: const Icon(Icons.cancel_outlined),
                                  label: const Text('Cancelar'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
