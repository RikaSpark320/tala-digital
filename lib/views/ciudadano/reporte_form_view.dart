import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../models/reporte_ciudadano.dart';
import '../../viewmodels/reportes_viewmodel.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/image_picker_helper.dart';

/// Crear o editar un reporte urbano con evidencia fotográfica.
class ReporteFormView extends StatefulWidget {
  const ReporteFormView({super.key, this.reporte});
  final ReporteCiudadano? reporte;

  @override
  State<ReporteFormView> createState() => _ReporteFormViewState();
}

class _ReporteFormViewState extends State<ReporteFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titulo;
  late final TextEditingController _descripcion;
  late final TextEditingController _ubicacion;
  late String _categoria;
  File? _foto;

  bool get _editando => widget.reporte != null;

  @override
  void initState() {
    super.initState();
    final r = widget.reporte;
    _titulo = TextEditingController(text: r?.titulo ?? '');
    _descripcion = TextEditingController(text: r?.descripcion ?? '');
    _ubicacion = TextEditingController(text: r?.ubicacion ?? '');
    _categoria = (r != null && AppConstants.categoriasReporte.contains(r.categoria))
        ? r.categoria
        : AppConstants.categoriasReporte.first;
  }

  @override
  void dispose() {
    _titulo.dispose();
    _descripcion.dispose();
    _ubicacion.dispose();
    super.dispose();
  }

  Future<void> _foto0() async {
    final f = await ImagePickerHelper.pick(context);
    if (f != null) setState(() => _foto = f);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final vm = context.read<ReportesViewModel>();
    final err = _editando
        ? await vm.editar(
            original: widget.reporte!,
            categoria: _categoria,
            titulo: _titulo.text,
            descripcion: _descripcion.text,
            ubicacion: _ubicacion.text,
            nuevaFoto: _foto,
          )
        : await vm.crear(
            categoria: _categoria,
            titulo: _titulo.text,
            descripcion: _descripcion.text,
            ubicacion: _ubicacion.text,
            foto: _foto,
          );
    if (!mounted) return;
    if (err != null) {
      AppUtils.snack(context, err, error: true);
      return;
    }
    AppUtils.snack(context, _editando ? 'Reporte actualizado' : 'Reporte enviado al Ayuntamiento', exito: true);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<ReportesViewModel>().saving;
    final fotoUrl = widget.reporte?.fotoUrl ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar reporte' : 'Nuevo reporte')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _categoria,
              decoration: const InputDecoration(labelText: 'Categoría', prefixIcon: Icon(Icons.category_outlined)),
              items: AppConstants.categoriasReporte.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _categoria = v ?? _categoria),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titulo,
              decoration: const InputDecoration(labelText: 'Título breve', prefixIcon: Icon(Icons.title)),
              validator: Validators.requerido,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descripcion,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(labelText: 'Descripción del problema', alignLabelWithHint: true),
              validator: Validators.requerido,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ubicacion,
              decoration: const InputDecoration(
                labelText: 'Ubicación (calle, número, colonia, referencias)',
                prefixIcon: Icon(Icons.place_outlined),
              ),
              validator: Validators.requerido,
            ),
            const SectionTitle('Evidencia fotográfica'),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: _foto != null
                  ? Image.file(_foto!, height: 200, fit: BoxFit.cover)
                  : fotoUrl.isNotEmpty
                      ? AppNetworkImage(url: fotoUrl, height: 200)
                      : Container(
                          height: 140,
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          child: const Center(child: Icon(Icons.add_a_photo_outlined, size: 48)),
                        ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _foto0,
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(_foto == null && fotoUrl.isEmpty ? 'Tomar o elegir foto' : 'Cambiar foto'),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: saving ? null : _guardar,
              icon: saving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send),
              label: Text(saving ? 'Enviando...' : (_editando ? 'Guardar cambios' : 'Enviar reporte')),
            ),
          ],
        ),
      ),
    );
  }
}
