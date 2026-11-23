import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../models/reporte_ciudadano.dart';
import '../../viewmodels/admin_viewmodel.dart';
import '../../widgets/common_widgets.dart';

class ReportesAdminView extends StatefulWidget {
  const ReportesAdminView({super.key});

  @override
  State<ReportesAdminView> createState() => _ReportesAdminViewState();
}

class _ReportesAdminViewState extends State<ReportesAdminView> {
  late final Stream<List<ReporteCiudadano>> _stream;
  String _filtro = 'todos';

  @override
  void initState() {
    super.initState();
    _stream = context.read<AdminViewModel>().reportes;
  }

  Future<void> _cambiarEstatus(ReporteCiudadano r) async {
    var estatus = ReporteEstatus.gestionables.contains(r.estatus) ? r.estatus : ReporteEstatus.pendiente;
    final comentario = TextEditingController(text: r.comentarioAdmin);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Actualizar estatus'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final s in ReporteEstatus.gestionables)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    estatus == s ? Icons.radio_button_checked : Icons.radio_button_off,
                    color: ReporteEstatus.color(s),
                  ),
                  title: Text(ReporteEstatus.label(s)),
                  onTap: () => setLocal(() => estatus = s),
                ),
              const SizedBox(height: 8),
              TextField(
                controller: comentario,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Comentario para el ciudadano (opcional)'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Guardar')),
          ],
        ),
      ),
    );
    final texto = comentario.text;
    comentario.dispose();
    if (ok != true || !mounted) return;
    final err = await context.read<AdminViewModel>().cambiarEstatusReporte(r, estatus, texto);
    if (!mounted) return;
    AppUtils.snack(context, err ?? 'Estatus actualizado', error: err != null, exito: err == null);
  }

  void _verFoto(String url) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: InteractiveViewer(child: Image.network(url, fit: BoxFit.contain)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const filtros = ['todos', ReporteEstatus.pendiente, ReporteEstatus.enProceso, ReporteEstatus.resuelto, ReporteEstatus.cancelado];
    return Scaffold(
      appBar: AppBar(title: const Text('Reportes Ciudadanos')),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                for (final f in filtros)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f == 'todos' ? 'Todos' : ReporteEstatus.label(f)),
                      selected: _filtro == f,
                      onSelected: (_) => setState(() => _filtro = f),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ReporteCiudadano>>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.hasError) return ErrorState(error: snap.error);
                if (!snap.hasData) return const LoadingState();
                final list = snap.data!.where((r) => _filtro == 'todos' || r.estatus == _filtro).toList();
                if (list.isEmpty) {
                  return const EmptyState(icon: Icons.inbox_outlined, message: 'No hay reportes en esta categoría.');
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final r = list[i];
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (r.fotoUrl.isNotEmpty)
                            GestureDetector(onTap: () => _verFoto(r.fotoUrl), child: AppNetworkImage(url: r.fotoUrl, height: 150)),
                          Padding(
                            padding: const EdgeInsets.all(12),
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
                                const SizedBox(height: 6),
                                InfoRow(label: 'Ubicación', value: r.ubicacion, icon: Icons.place_outlined),
                                InfoRow(label: 'Ciudadano', value: r.ownerEmail, icon: Icons.person_outline),
                                if (r.comentarioAdmin.isNotEmpty)
                                  InfoRow(label: 'Comentario', value: r.comentarioAdmin, icon: Icons.comment_outlined),
                                if (r.estatus != ReporteEstatus.cancelado) ...[
                                  const SizedBox(height: 8),
                                  OutlinedButton.icon(
                                    onPressed: () => _cambiarEstatus(r),
                                    icon: const Icon(Icons.sync_alt),
                                    label: const Text('Cambiar estatus'),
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
            ),
          ),
        ],
      ),
    );
  }
}
