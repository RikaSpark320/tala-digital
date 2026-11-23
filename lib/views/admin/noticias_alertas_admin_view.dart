import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../models/alerta_seguridad.dart';
import '../../models/noticia_comunicado.dart';
import '../../viewmodels/admin_viewmodel.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/image_picker_helper.dart';

class NoticiasAlertasAdminView extends StatelessWidget {
  const NoticiasAlertasAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Comunicados y Alertas'),
          bottom: TabBar(
            labelColor: Theme.of(context).appBarTheme.foregroundColor,
            unselectedLabelColor: Theme.of(context).appBarTheme.foregroundColor?.withValues(alpha: 0.7),
            indicatorColor: Theme.of(context).appBarTheme.foregroundColor,
            tabs: const [
              Tab(icon: Icon(Icons.warning_amber_rounded), text: 'Alerta de Seguridad'),
              Tab(icon: Icon(Icons.campaign_outlined), text: 'Comunicados'),
            ],
          ),
        ),
        body: const TabBarView(children: [_AlertaTab(), _ComunicadosTab()]),
      ),
    );
  }
}

// ---------------------------------------------------------------- Alerta global
class _AlertaTab extends StatefulWidget {
  const _AlertaTab();

  @override
  State<_AlertaTab> createState() => _AlertaTabState();
}

class _AlertaTabState extends State<_AlertaTab> {
  final _formKey = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _mensaje = TextEditingController();
  String _nivel = AppConstants.nivelesAlerta.first;
  bool _activa = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    context.read<AdminViewModel>().alerta.first.then((a) {
      if (!mounted) return;
      setState(() {
        _titulo.text = a.titulo;
        _mensaje.text = a.mensaje;
        _nivel = AppConstants.nivelesAlerta.contains(a.nivel) ? a.nivel : AppConstants.nivelesAlerta.first;
        _activa = a.activa;
        _loaded = true;
      });
    }).catchError((Object e) {
      if (mounted) setState(() => _loaded = true);
    });
  }

  @override
  void dispose() {
    _titulo.dispose();
    _mensaje.dispose();
    super.dispose();
  }

  Future<void> _guardar(bool activa) async {
    if (activa && !_formKey.currentState!.validate()) return;
    final err = await context.read<AdminViewModel>().guardarAlerta(AlertaSeguridad(
          activa: activa,
          titulo: _titulo.text.trim(),
          mensaje: _mensaje.text.trim(),
          nivel: _nivel,
        ));
    if (!mounted) return;
    if (err != null) {
      AppUtils.snack(context, err, error: true);
      return;
    }
    setState(() => _activa = activa);
    AppUtils.snack(
      context,
      activa ? 'Alerta ACTIVADA: los ciudadanos verán el aviso emergente' : 'Alerta desactivada',
      exito: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const LoadingState();
    final busy = context.watch<AdminViewModel>().busy;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: _activa ? AppColors.emergencia.withValues(alpha: 0.12) : null,
            child: ListTile(
              leading: Icon(
                _activa ? Icons.notifications_active : Icons.notifications_off_outlined,
                color: _activa ? AppColors.emergencia : null,
              ),
              title: Text(_activa ? 'Alerta ACTIVA' : 'Sin alerta activa'),
              subtitle: const Text('Protección Civil / Seguridad Pública de Tala'),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _titulo,
            decoration: const InputDecoration(labelText: 'Título de la alerta', prefixIcon: Icon(Icons.title)),
            validator: Validators.requerido,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _mensaje,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(labelText: 'Mensaje para la población', alignLabelWithHint: true),
            validator: Validators.requerido,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _nivel,
            decoration: const InputDecoration(labelText: 'Nivel', prefixIcon: Icon(Icons.speed)),
            items: AppConstants.nivelesAlerta.map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
            onChanged: (v) => setState(() => _nivel = v ?? _nivel),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppColors.emergencia, foregroundColor: Colors.white),
            onPressed: busy ? null : () => _guardar(true),
            icon: const Icon(Icons.campaign),
            label: Text(_activa ? 'Actualizar alerta activa' : 'ACTIVAR ALERTA'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: busy || !_activa ? null : () => _guardar(false),
            icon: const Icon(Icons.notifications_off_outlined),
            label: const Text('Desactivar alerta'),
          ),
          const SizedBox(height: 16),
          Text(
            'Tip: para enviar además una notificación push a todos los dispositivos, usa Firebase Console › '
            'Messaging › Nueva campaña, con el tema "${AppConstants.topicAlertas}".',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Comunicados
class _ComunicadosTab extends StatefulWidget {
  const _ComunicadosTab();

  @override
  State<_ComunicadosTab> createState() => _ComunicadosTabState();
}

class _ComunicadosTabState extends State<_ComunicadosTab> {
  final _formKey = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _contenido = TextEditingController();
  String _tipo = NoticiaTipo.presidencia;
  File? _imagen;
  late final Stream<List<NoticiaComunicado>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<AdminViewModel>().noticias;
  }

  @override
  void dispose() {
    _titulo.dispose();
    _contenido.dispose();
    super.dispose();
  }

  Future<void> _publicar() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final err = await context.read<AdminViewModel>().publicarNoticia(
          titulo: _titulo.text,
          contenido: _contenido.text,
          tipo: _tipo,
          imagen: _imagen,
        );
    if (!mounted) return;
    if (err != null) {
      AppUtils.snack(context, err, error: true);
      return;
    }
    AppUtils.snack(context, 'Comunicado publicado', exito: true);
    _titulo.clear();
    _contenido.clear();
    setState(() => _imagen = null);
  }

  Future<void> _eliminar(NoticiaComunicado n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar comunicado'),
        content: Text('¿Eliminar "${n.titulo}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final err = await context.read<AdminViewModel>().eliminarNoticia(n);
    if (!mounted) return;
    AppUtils.snack(context, err ?? 'Comunicado eliminado', error: err != null);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AdminViewModel>().busy;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: NoticiaTipo.presidencia, label: Text('Presidencia'), icon: Icon(Icons.account_balance)),
                      ButtonSegment(value: NoticiaTipo.noticia, label: Text('Noticia'), icon: Icon(Icons.newspaper)),
                    ],
                    selected: {_tipo},
                    onSelectionChanged: (s) => setState(() => _tipo = s.first),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _titulo,
                    decoration: const InputDecoration(labelText: 'Título'),
                    validator: Validators.requerido,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _contenido,
                    minLines: 4,
                    maxLines: 10,
                    decoration: const InputDecoration(labelText: 'Contenido', alignLabelWithHint: true),
                    validator: Validators.requerido,
                  ),
                  const SizedBox(height: 12),
                  if (_imagen != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(_imagen!, height: 150, fit: BoxFit.cover),
                    ),
                  TextButton.icon(
                    onPressed: () async {
                      final f = await ImagePickerHelper.pick(context);
                      if (f != null) setState(() => _imagen = f);
                    },
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(_imagen == null ? 'Agregar imagen (opcional)' : 'Cambiar imagen'),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: busy ? null : _publicar,
                    icon: busy
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.send),
                    label: const Text('Publicar'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SectionTitle('Publicados'),
        StreamBuilder<List<NoticiaComunicado>>(
          stream: _stream,
          builder: (context, snap) {
            if (snap.hasError) return ErrorState(error: snap.error);
            if (!snap.hasData) return const LoadingState();
            final list = snap.data!;
            if (list.isEmpty) return const EmptyState(icon: Icons.campaign_outlined, message: 'Sin comunicados.');
            return Column(
              children: list
                  .map((n) => Card(
                        child: ListTile(
                          leading: Icon(
                            n.tipo == NoticiaTipo.presidencia ? Icons.account_balance : Icons.newspaper,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(n.titulo),
                          subtitle: Text('${NoticiaTipo.label(n.tipo)} · ${AppUtils.fecha(n.fecha)}'),
                          trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _eliminar(n)),
                        ),
                      ))
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}
