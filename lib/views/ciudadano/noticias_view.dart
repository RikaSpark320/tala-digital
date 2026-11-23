import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../models/institucional_config_model.dart';
import '../../models/noticia_comunicado.dart';
import '../../viewmodels/ciudadano_viewmodel.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/institutional_logo_widget.dart';

/// Mensajes de la Presidencia Municipal de Tala y noticias oficiales.
class NoticiasView extends StatefulWidget {
  const NoticiasView({super.key});

  @override
  State<NoticiasView> createState() => _NoticiasViewState();
}

class _NoticiasViewState extends State<NoticiasView> {
  late final Stream<List<NoticiaComunicado>> _stream;
  String _filtro = 'todos';

  @override
  void initState() {
    super.initState();
    _stream = context.read<CiudadanoViewModel>().noticias;
  }

  void _abrir(NoticiaComunicado n) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        builder: (ctx, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            if (n.imagenUrl.isNotEmpty)
              ClipRRect(borderRadius: BorderRadius.circular(12), child: AppNetworkImage(url: n.imagenUrl, height: 200)),
            const SizedBox(height: 12),
            Text(NoticiaTipo.label(n.tipo).toUpperCase(),
                style: TextStyle(color: Theme.of(ctx).colorScheme.primary, fontWeight: FontWeight.w700, fontSize: 12)),
            const SizedBox(height: 4),
            Text(n.titulo, style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('${n.autor} · ${AppUtils.fecha(n.fecha, conHora: true)}', style: Theme.of(ctx).textTheme.bodySmall),
            const Divider(height: 24),
            Text(n.contenido, style: const TextStyle(height: 1.5)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Comunicación Oficial')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 130,
              color: Theme.of(context).colorScheme.primaryContainer,
              child: const InstitutionalLogoWidget(
                type: LogoType.bannerPresidencia,
                height: 130,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(label: const Text('Todos'), selected: _filtro == 'todos', onSelected: (_) => setState(() => _filtro = 'todos')),
              ChoiceChip(
                label: const Text('Presidencia'),
                selected: _filtro == NoticiaTipo.presidencia,
                onSelected: (_) => setState(() => _filtro = NoticiaTipo.presidencia),
              ),
              ChoiceChip(
                label: const Text('Noticias'),
                selected: _filtro == NoticiaTipo.noticia,
                onSelected: (_) => setState(() => _filtro = NoticiaTipo.noticia),
              ),
            ],
          ),
          const SizedBox(height: 8),
          StreamBuilder<List<NoticiaComunicado>>(
            stream: _stream,
            builder: (context, snap) {
              if (snap.hasError) return ErrorState(error: snap.error);
              if (!snap.hasData) return const LoadingState();
              final list = snap.data!.where((n) => _filtro == 'todos' || n.tipo == _filtro).toList();
              if (list.isEmpty) {
                return const EmptyState(icon: Icons.campaign_outlined, message: 'No hay publicaciones.');
              }
              return Column(
                children: list
                    .map((n) => Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => _abrir(n),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AppNetworkImage(url: n.imagenUrl, height: 150),
                                Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        NoticiaTipo.label(n.tipo).toUpperCase(),
                                        style: TextStyle(
                                          color: Theme.of(context).colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(n.titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                                      const SizedBox(height: 4),
                                      Text(n.contenido, maxLines: 3, overflow: TextOverflow.ellipsis),
                                      const SizedBox(height: 6),
                                      Text(AppUtils.fecha(n.fecha), style: Theme.of(context).textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
