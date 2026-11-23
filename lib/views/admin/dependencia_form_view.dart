import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../models/dependencia_model.dart';
import '../../viewmodels/dependencias_viewmodel.dart';
import '../../widgets/encargado_avatar.dart';
import '../../widgets/image_picker_helper.dart';

/// Alta / edición de la ficha de una dependencia, incluyendo la foto del encargado.
class DependenciaFormView extends StatefulWidget {
  const DependenciaFormView({super.key, this.dependencia});
  final DependenciaModel? dependencia;

  @override
  State<DependenciaFormView> createState() => _DependenciaFormViewState();
}

class _DependenciaFormViewState extends State<DependenciaFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _descripcion;
  late final TextEditingController _horario;
  late final TextEditingController _servicios;
  late final TextEditingController _telefono;
  late final TextEditingController _ubicacion;
  late final TextEditingController _encargado;
  late final TextEditingController _cargo;
  File? _foto;

  bool get _editando => widget.dependencia != null;

  @override
  void initState() {
    super.initState();
    final d = widget.dependencia;
    _nombre = TextEditingController(text: d?.nombre ?? '');
    _descripcion = TextEditingController(text: d?.descripcion ?? '');
    _horario = TextEditingController(text: d?.horario ?? 'Lunes a viernes de 9:00 a 15:00 h');
    _servicios = TextEditingController(text: d?.servicios.join('\n') ?? '');
    _telefono = TextEditingController(text: d?.telefono ?? '');
    _ubicacion = TextEditingController(text: d?.ubicacion ?? '');
    _encargado = TextEditingController(text: d?.encargadoNombre ?? '');
    _cargo = TextEditingController(text: d?.encargadoCargo ?? '');
  }

  @override
  void dispose() {
    for (final c in [_nombre, _descripcion, _horario, _servicios, _telefono, _ubicacion, _encargado, _cargo]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _elegirFoto() async {
    final f = await ImagePickerHelper.pick(context);
    if (f != null) setState(() => _foto = f);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final servicios = _servicios.text
        .split(RegExp(r'[\n,]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final dep = DependenciaModel(
      id: widget.dependencia?.id ?? '',
      nombre: _nombre.text.trim(),
      descripcion: _descripcion.text.trim(),
      horario: _horario.text.trim(),
      servicios: servicios,
      telefono: _telefono.text.trim(),
      ubicacion: _ubicacion.text.trim(),
      encargadoNombre: _encargado.text.trim(),
      encargadoCargo: _cargo.text.trim(),
      encargadoFotoUrl: widget.dependencia?.encargadoFotoUrl ?? '',
    );
    final err = await context.read<DependenciasViewModel>().guardar(dep, fotoEncargado: _foto);
    if (!mounted) return;
    if (err != null) {
      AppUtils.snack(context, err, error: true);
      return;
    }
    AppUtils.snack(context, _editando ? 'Dependencia actualizada' : 'Dependencia creada', exito: true);
    Navigator.pop(context);
  }

  Widget _f(TextEditingController c, String label, {IconData? icon, int lines = 1, bool required = true, TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        minLines: lines,
        maxLines: lines == 1 ? 1 : lines + 3,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon) : null,
          alignLabelWithHint: lines > 1,
        ),
        validator: required ? Validators.requerido : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<DependenciasViewModel>().saving;
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar dependencia' : 'Nueva dependencia')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Stack(
                children: [
                  EncargadoAvatar(
                    nombre: _encargado.text,
                    url: widget.dependencia?.encargadoFotoUrl ?? '',
                    localFile: _foto,
                    radius: 56,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: IconButton.filled(
                      onPressed: _elegirFoto,
                      icon: const Icon(Icons.photo_camera),
                      tooltip: 'Foto del encargado (cámara o galería)',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            const Center(child: Text('Fotografía de la persona encargada')),
            const SizedBox(height: 16),
            Autocomplete<String>(
              initialValue: TextEditingValue(text: _nombre.text),
              optionsBuilder: (v) => AppConstants.dependenciasBase
                  .where((d) => d.toLowerCase().contains(v.text.toLowerCase())),
              onSelected: (v) => _nombre.text = v,
              fieldViewBuilder: (context, ctrl, focus, onSubmit) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: ctrl,
                  focusNode: focus,
                  onChanged: (v) => _nombre.text = v,
                  decoration: const InputDecoration(labelText: 'Nombre del área', prefixIcon: Icon(Icons.apartment)),
                  validator: Validators.requerido,
                ),
              ),
            ),
            _f(_descripcion, 'Descripción', icon: Icons.notes, lines: 2),
            _f(_horario, 'Horario de atención', icon: Icons.schedule),
            _f(_servicios, 'Catálogo de servicios (uno por línea)', icon: Icons.list_alt, lines: 3),
            _f(_telefono, 'Teléfono', icon: Icons.phone_outlined, type: TextInputType.phone),
            _f(_ubicacion, 'Ubicación', icon: Icons.place_outlined),
            const Divider(height: 24),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextFormField(
                controller: _encargado,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Nombre del encargado(a)', prefixIcon: Icon(Icons.badge_outlined)),
                validator: Validators.requerido,
              ),
            ),
            _f(_cargo, 'Cargo', icon: Icons.work_outline),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: saving ? null : _guardar,
              icon: saving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save_outlined),
              label: Text(saving ? 'Guardando...' : 'Guardar dependencia'),
            ),
          ],
        ),
      ),
    );
  }
}
