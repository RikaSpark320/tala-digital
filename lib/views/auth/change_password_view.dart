import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../models/institucional_config_model.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/institutional_logo_widget.dart';

/// Obliga al ciudadano a reemplazar su contraseña temporal en el primer acceso.
class ChangePasswordView extends StatefulWidget {
  const ChangePasswordView({super.key});

  @override
  State<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<ChangePasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _actual = TextEditingController();
  final _nueva = TextEditingController();
  final _confirmar = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _actual.dispose();
    _nueva.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final err = await context.read<AuthViewModel>().changeInitialPassword(
          current: _actual.text,
          nueva: _nueva.text,
        );
    if (!mounted) return;
    if (err != null) {
      AppUtils.snack(context, err, error: true);
    } else {
      AppUtils.snack(context, 'Contraseña actualizada. ¡Bienvenido(a) a Tala Digital!', exito: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Actualiza tu contraseña'),
        automaticallyImplyLeading: false,
        actions: const [LogoutButton()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: InstitutionalLogoWidget(type: LogoType.escudo, height: 90, width: 90)),
              const SizedBox(height: 16),
              Text(
                'Hola ${vm.user?.nombre ?? ''}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Por tu seguridad debes reemplazar la contraseña temporal que te entregó el Ayuntamiento antes de continuar.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _actual,
                obscureText: _obscure,
                decoration: const InputDecoration(
                  labelText: 'Contraseña temporal',
                  prefixIcon: Icon(Icons.key_outlined),
                ),
                validator: Validators.requerido,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nueva,
                obscureText: _obscure,
                decoration: const InputDecoration(
                  labelText: 'Nueva contraseña',
                  helperText: 'Mínimo 8 caracteres, con letras y números',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                validator: Validators.password,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _confirmar,
                obscureText: _obscure,
                decoration: const InputDecoration(
                  labelText: 'Confirmar nueva contraseña',
                  prefixIcon: Icon(Icons.lock_reset_outlined),
                ),
                validator: (v) => v != _nueva.text ? 'Las contraseñas no coinciden' : null,
              ),
              CheckboxListTile(
                value: !_obscure,
                onChanged: (v) => setState(() => _obscure = !(v ?? false)),
                title: const Text('Mostrar contraseñas'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: vm.busy ? null : _submit,
                icon: vm.busy
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.check),
                label: const Text('Guardar y continuar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
