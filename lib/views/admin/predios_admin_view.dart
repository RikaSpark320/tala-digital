import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../models/predio_catastral.dart';
import '../../models/user_model.dart';
import '../../viewmodels/admin_viewmodel.dart';
import '../../widgets/ciudadano_picker.dart';
import '../../widgets/common_widgets.dart';

class PrediosAdminView extends StatefulWidget {
  const PrediosAdminView({super.key});

  @override
  State<PrediosAdminView> createState() => _PrediosAdminViewState();
}

class _PrediosAdminViewState extends State<PrediosAdminView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _clave = TextEditingController();
  final _direccion = TextEditingController();
  final _colonia = TextEditingController();
  final _superficie = TextEditingController();
  final _adeudo = TextEditingController();
  final _recargos = TextEditingController(text: '0');
  final _periodos = TextEditingController();
  late final Stream<List<PredioCatastral>> _predios;
  late final Stream<List<UserModel>> _ciudadanos;

  @override
  void initState() {
    super.initState();
    final vm = context.read<AdminViewModel>();
    _predios = vm.predios;
    _ciudadanos = vm.ciudadanos;
  }

  @override
  void dispose() {
    for (final c in [_email, _clave, _direccion, _colonia, _superficie, _adeudo, _recargos, _periodos]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final err = await context.read<AdminViewModel>().asignarPredio(
          emailTitular: _email.text,
          claveCatastral: _clave.text,
          direccion: _direccion.text,
          coloniaLocalidad: _colonia.text,
          superficie: AppUtils.parseDouble(_superficie.text),
          adeudoBase: AppUtils.parseDouble(_adeudo.text),
          recargos: AppUtils.parseDouble(_recargos.text),
          periodos: _periodos.text,
        );
    if (!mounted) return;
    if (err != null) {
      AppUtils.snack(context, err, error: true);
      return;
    }
    AppUtils.snack(context, 'Predio asignado correctamente', exito: true);
    for (final c in [_clave, _direccion, _colonia, _superficie, _adeudo, _periodos]) {
      c.clear();
    }
    _recargos.text = '0';
  }

  Future<void> _eliminar(PredioCatastral p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar predio'),
        content: Text('¿Desvincular el predio ${p.claveCatastral} de ${p.ownerEmail}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final err = await context.read<AdminViewModel>().eliminarPredio(p);
    if (!mounted) return;
    AppUtils.snack(context, err ?? 'Predio eliminado', error: err != null);
  }

  Widget _field(TextEditingController c, String label,
      {bool number = false, String? Function(String?)? validator, IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        decoration: InputDecoration(labelText: label, prefixIcon: icon != null ? Icon(icon) : null),
        validator: validator ?? (number ? Validators.numero : Validators.requerido),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AdminViewModel>().busy;
    return Scaffold(
      appBar: AppBar(title: const Text('Gestión Catastral')),
      body: ListView(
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
                    const Text('Vincular predio a ciudadano', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CiudadanoEmailField(controller: _email, ciudadanos: _ciudadanos),
                    ),
                    _field(_clave, 'Clave catastral', icon: Icons.qr_code_2),
                    _field(_direccion, 'Dirección', icon: Icons.place_outlined),
                    _field(_colonia, 'Colonia / Localidad', icon: Icons.map_outlined),
                    _field(_superficie, 'Superficie (m²)', number: true, icon: Icons.square_foot),
                    Row(
                      children: [
                        Expanded(child: _field(_adeudo, 'Adeudo base (MXN)', number: true)),
                        const SizedBox(width: 10),
                        Expanded(child: _field(_recargos, 'Recargos (MXN)', number: true)),
                      ],
                    ),
                    _field(_periodos, 'Periodos adeudados (ej. 2025-2026)', icon: Icons.calendar_month_outlined),
                    FilledButton.icon(
                      onPressed: busy ? null : _submit,
                      icon: busy
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.link),
                      label: const Text('Asignar predio'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SectionTitle('Padrón de predios'),
          StreamBuilder<List<PredioCatastral>>(
            stream: _predios,
            builder: (context, snap) {
              if (snap.hasError) return ErrorState(error: snap.error);
              if (!snap.hasData) return const LoadingState();
              final list = snap.data!;
              if (list.isEmpty) return const EmptyState(icon: Icons.home_work_outlined, message: 'Sin predios registrados.');
              return Column(
                children: list
                    .map((p) => Card(
                          child: ListTile(
                            leading: Icon(Icons.home_work_outlined, color: Theme.of(context).colorScheme.primary),
                            title: Text('${p.claveCatastral} · ${AppUtils.mxn(p.total)}'),
                            subtitle: Text('${p.direccion}, ${p.coloniaLocalidad}\n${p.ownerEmail}'),
                            isThreeLine: true,
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                StatusChip(
                                  label: p.pagado ? 'Pagado' : 'Pendiente',
                                  color: p.pagado ? AppColors.exito : AppColors.pendiente,
                                ),
                                InkWell(
                                  onTap: () => _eliminar(p),
                                  child: const Padding(
                                    padding: EdgeInsets.only(top: 4),
                                    child: Icon(Icons.delete_outline, size: 20),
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
