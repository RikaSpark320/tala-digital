import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../models/user_model.dart';
import '../../viewmodels/admin_viewmodel.dart';
import '../../widgets/common_widgets.dart';

class AltaCiudadanoView extends StatefulWidget {
  const AltaCiudadanoView({super.key});

  @override
  State<AltaCiudadanoView> createState() => _AltaCiudadanoViewState();
}

class _AltaCiudadanoViewState extends State<AltaCiudadanoView> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _telefono = TextEditingController();
  final _password = TextEditingController(text: AppUtils.generarPasswordTemporal());
  String _role = AppConstants.roleCiudadano;
  late Stream<List<UserModel>> _usuarios;

  bool get _esSupervisor => _role == AppConstants.roleSupervisor;

  @override
  void initState() {
    super.initState();
    _usuarios = context.read<AdminViewModel>().usuariosPorRol(_role);
  }

  void _cambiarRol(String role) {
    setState(() {
      _role = role;
      _usuarios = context.read<AdminViewModel>().usuariosPorRol(role);
    });
  }

  @override
  void dispose() {
    _nombre.dispose();
    _email.dispose();
    _telefono.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final r = await context.read<AdminViewModel>().altaCiudadano(
          nombre: _nombre.text,
          email: _email.text,
          telefono: _telefono.text,
          passwordTemporal: _password.text,
          role: _role,
        );
    if (!mounted) return;
    if (r.error != null) {
      AppUtils.snack(context, r.error!, error: true);
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: AppColors.exito, size: 44),
        title: Text(_esSupervisor ? 'Supervisor registrado' : 'Ciudadano registrado'),
        content: SelectableText(
          'Entrega estas credenciales al ${_esSupervisor ? 'supervisor' : 'ciudadano'}:\n\n'
          'Correo: ${r.email}\nContraseña temporal: ${r.password}\n\n'
          'Se le pedirá cambiarla en su primer inicio de sesión.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: 'Correo: ${r.email}\nContraseña temporal: ${r.password}'));
              Navigator.pop(ctx);
            },
            child: const Text('Copiar y cerrar'),
          ),
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cerrar')),
        ],
      ),
    );
    _formKey.currentState!.reset();
    _nombre.clear();
    _email.clear();
    _telefono.clear();
    setState(() => _password.text = AppUtils.generarPasswordTemporal());
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AdminViewModel>().busy;
    return Scaffold(
      appBar: AppBar(title: const Text('Alta de usuarios')),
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
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: AppConstants.roleCiudadano,
                          label: Text('Ciudadano'),
                          icon: Icon(Icons.person_outline),
                        ),
                        ButtonSegment(
                          value: AppConstants.roleSupervisor,
                          label: Text('Supervisor'),
                          icon: Icon(Icons.visibility_outlined),
                        ),
                      ],
                      selected: {_role},
                      onSelectionChanged: (s) => _cambiarRol(s.first),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _esSupervisor
                          ? 'El supervisor solo consulta: ve el dashboard de estadísticas, trámites y reportes, sin poder modificar nada.'
                          : 'El correo electrónico es el identificador único del ciudadano (evita conflictos por homonimia).',
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _nombre,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Nombre completo', prefixIcon: Icon(Icons.person_outline)),
                      validator: Validators.requerido,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Correo electrónico', prefixIcon: Icon(Icons.email_outlined)),
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _telefono,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Teléfono (opcional)', prefixIcon: Icon(Icons.phone_outlined)),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      decoration: InputDecoration(
                        labelText: 'Contraseña temporal',
                        prefixIcon: const Icon(Icons.key_outlined),
                        suffixIcon: IconButton(
                          tooltip: 'Generar otra',
                          icon: const Icon(Icons.autorenew),
                          onPressed: () => setState(() => _password.text = AppUtils.generarPasswordTemporal()),
                        ),
                      ),
                      validator: Validators.password,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: busy ? null : _submit,
                      icon: busy
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.person_add_alt_1),
                      label: Text(_esSupervisor ? 'Registrar supervisor' : 'Registrar ciudadano'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SectionTitle(_esSupervisor ? 'Supervisores registrados' : 'Ciudadanos registrados'),
          StreamBuilder<List<UserModel>>(
            stream: _usuarios,
            builder: (context, snap) {
              if (snap.hasError) return ErrorState(error: snap.error);
              if (!snap.hasData) return const LoadingState();
              final list = snap.data!;
              if (list.isEmpty) return const EmptyState(icon: Icons.people_outline, message: 'Aún no hay usuarios de este tipo.');
              return Column(
                children: list
                    .map((u) => Card(
                          child: ListTile(
                            leading: const CircleAvatar(child: Icon(Icons.person)),
                            title: Text(u.nombre),
                            subtitle: Text('${u.email}${u.telefono.isNotEmpty ? ' · ${u.telefono}' : ''}'),
                            trailing: u.mustChangePassword
                                ? const StatusChip(label: 'Temporal', color: AppColors.pendiente)
                                : const StatusChip(label: 'Activo', color: AppColors.exito),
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
