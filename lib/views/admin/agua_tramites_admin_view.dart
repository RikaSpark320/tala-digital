import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../models/contrato_agua_model.dart';
import '../../models/tramite_model.dart';
import '../../models/user_model.dart';
import '../../viewmodels/admin_viewmodel.dart';
import '../../widgets/ciudadano_picker.dart';
import '../../widgets/common_widgets.dart';

class AguaTramitesAdminView extends StatelessWidget {
  const AguaTramitesAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).appBarTheme.foregroundColor;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Agua Potable y Trámites'),
          bottom: TabBar(
            labelColor: fg,
            unselectedLabelColor: fg?.withValues(alpha: 0.7),
            indicatorColor: fg,
            tabs: const [
              Tab(icon: Icon(Icons.water_drop_outlined), text: 'Agua Potable'),
              Tab(icon: Icon(Icons.assignment_outlined), text: 'Trámites'),
            ],
          ),
        ),
        body: const TabBarView(children: [_AguaTab(), _TramitesTab()]),
      ),
    );
  }
}

// ---------------------------------------------------------------- Agua
class _AguaTab extends StatefulWidget {
  const _AguaTab();

  @override
  State<_AguaTab> createState() => _AguaTabState();
}

class _AguaTabState extends State<_AguaTab> {
  final _formKey = GlobalKey<FormState>();
  final _contrato = TextEditingController();
  final _email = TextEditingController();
  final _titular = TextEditingController();
  final _direccion = TextEditingController();
  final _adeudo = TextEditingController();
  final _periodos = TextEditingController();
  late final Stream<List<ContratoAgua>> _stream;
  late final Stream<List<UserModel>> _ciudadanos;

  @override
  void initState() {
    super.initState();
    final vm = context.read<AdminViewModel>();
    _stream = vm.contratosAgua;
    _ciudadanos = vm.ciudadanos;
  }

  @override
  void dispose() {
    for (final c in [_contrato, _email, _titular, _direccion, _adeudo, _periodos]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final err = await context.read<AdminViewModel>().registrarContratoAgua(
          numeroContrato: _contrato.text,
          titular: _titular.text,
          emailTitular: _email.text,
          direccion: _direccion.text,
          adeudo: AppUtils.parseDouble(_adeudo.text),
          periodos: _periodos.text,
        );
    if (!mounted) return;
    if (err != null) {
      AppUtils.snack(context, err, error: true);
      return;
    }
    AppUtils.snack(context, 'Contrato registrado', exito: true);
    for (final c in [_contrato, _email, _titular, _direccion, _adeudo, _periodos]) {
      c.clear();
    }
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
                  const Text('Registrar contrato de Agua Potable', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _contrato,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(labelText: 'Número de contrato (ej. AP-00123)', prefixIcon: Icon(Icons.numbers)),
                    validator: Validators.requerido,
                  ),
                  const SizedBox(height: 12),
                  CiudadanoEmailField(
                    controller: _email,
                    ciudadanos: _ciudadanos,
                    onSelected: (u) => _titular.text = u.nombre,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _titular,
                    decoration: const InputDecoration(labelText: 'Nombre del titular', prefixIcon: Icon(Icons.person_outline)),
                    validator: Validators.requerido,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _direccion,
                    decoration: const InputDecoration(labelText: 'Domicilio del servicio', prefixIcon: Icon(Icons.place_outlined)),
                    validator: Validators.requerido,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _adeudo,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'Adeudo (MXN)'),
                          validator: Validators.numero,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _periodos,
                          decoration: const InputDecoration(labelText: 'Periodos'),
                          validator: Validators.requerido,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: busy ? null : _guardar,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Registrar contrato'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SectionTitle('Contratos registrados'),
        StreamBuilder<List<ContratoAgua>>(
          stream: _stream,
          builder: (context, snap) {
            if (snap.hasError) return ErrorState(error: snap.error);
            if (!snap.hasData) return const LoadingState();
            final list = snap.data!;
            if (list.isEmpty) return const EmptyState(icon: Icons.water_drop_outlined, message: 'Sin contratos.');
            return Column(
              children: list
                  .map((c) => Card(
                        child: ListTile(
                          leading: Icon(Icons.water_drop, color: Theme.of(context).colorScheme.primary),
                          title: Text('${c.numeroContrato} · ${AppUtils.mxn(c.adeudo)}'),
                          subtitle: Text('${c.titular}\n${c.direccion}'),
                          isThreeLine: true,
                          trailing: StatusChip(
                            label: c.pagado ? 'Pagado' : 'Pendiente',
                            color: c.pagado ? AppColors.exito : AppColors.pendiente,
                          ),
                          onLongPress: () async {
                            final err = await context.read<AdminViewModel>().eliminarContratoAgua(c);
                            if (context.mounted) {
                              AppUtils.snack(context, err ?? 'Contrato eliminado', error: err != null);
                            }
                          },
                        ),
                      ))
                  .toList(),
            );
          },
        ),
        Text('Mantén presionado un contrato para eliminarlo.', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

// ---------------------------------------------------------------- Trámites
class _TramitesTab extends StatefulWidget {
  const _TramitesTab();

  @override
  State<_TramitesTab> createState() => _TramitesTabState();
}

class _TramitesTabState extends State<_TramitesTab> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  String _tipo = AppConstants.tiposTramite.first;
  String _dependencia = AppConstants.dependenciasBase.first;
  late final Stream<List<TramiteModel>> _stream;
  late final Stream<List<UserModel>> _ciudadanos;

  @override
  void initState() {
    super.initState();
    final vm = context.read<AdminViewModel>();
    _stream = vm.tramites;
    _ciudadanos = vm.ciudadanos;
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;
    final err = await context.read<AdminViewModel>().registrarTramite(
          emailTitular: _email.text,
          tipo: _tipo,
          dependencia: _dependencia,
        );
    if (!mounted) return;
    if (err != null) {
      AppUtils.snack(context, err, error: true);
      return;
    }
    AppUtils.snack(context, 'Trámite registrado', exito: true);
    _email.clear();
  }

  Future<void> _cambiar(TramiteModel t) async {
    var estatus = t.estatus;
    final obs = TextEditingController(text: t.observaciones);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Trámite ${t.folio}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final s in TramiteEstatus.todos)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    estatus == s ? Icons.radio_button_checked : Icons.radio_button_off,
                    color: TramiteEstatus.color(s),
                  ),
                  title: Text(TramiteEstatus.label(s)),
                  onTap: () => setLocal(() => estatus = s),
                ),
              TextField(controller: obs, decoration: const InputDecoration(labelText: 'Observaciones')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Guardar')),
          ],
        ),
      ),
    );
    final texto = obs.text;
    obs.dispose();
    if (ok != true || !mounted) return;
    final err = await context.read<AdminViewModel>().cambiarEstatusTramite(t, estatus, texto);
    if (!mounted) return;
    AppUtils.snack(context, err ?? 'Trámite actualizado', error: err != null, exito: err == null);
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
                  const Text('Registrar trámite', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 12),
                  CiudadanoEmailField(controller: _email, ciudadanos: _ciudadanos),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _tipo,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Tipo de trámite'),
                    items: AppConstants.tiposTramite.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (v) => setState(() => _tipo = v ?? _tipo),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _dependencia,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Dependencia'),
                    items: AppConstants.dependenciasBase.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (v) => setState(() => _dependencia = v ?? _dependencia),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: busy ? null : _registrar,
                    icon: const Icon(Icons.add_task),
                    label: const Text('Registrar trámite (folio automático)'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SectionTitle('Trámites en curso'),
        StreamBuilder<List<TramiteModel>>(
          stream: _stream,
          builder: (context, snap) {
            if (snap.hasError) return ErrorState(error: snap.error);
            if (!snap.hasData) return const LoadingState();
            final list = snap.data!;
            if (list.isEmpty) return const EmptyState(icon: Icons.assignment_outlined, message: 'Sin trámites.');
            return Column(
              children: list
                  .map((t) => Card(
                        child: ListTile(
                          title: Text('${t.folio} · ${t.tipo}'),
                          subtitle: Text('${t.ownerEmail}\n${t.dependencia} · ${AppUtils.fecha(t.fechaSolicitud)}'),
                          isThreeLine: true,
                          trailing: StatusChip(label: TramiteEstatus.label(t.estatus), color: TramiteEstatus.color(t.estatus)),
                          onTap: () => _cambiar(t),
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
