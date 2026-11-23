import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../models/institucional_config_model.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/institutional_logo_widget.dart';
import 'admin/admin_home_view.dart';
import 'auth/change_password_view.dart';
import 'auth/login_view.dart';
import 'ciudadano/ciudadano_home_view.dart';
import 'supervisor/supervisor_home_view.dart';

/// Decide la pantalla inicial según la sesión y el rol almacenado en Firestore.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    switch (vm.status) {
      case AuthStatus.initializing:
        return const SplashView();
      case AuthStatus.unauthenticated:
        return const LoginView();
      case AuthStatus.authenticated:
        final user = vm.user!;
        if (user.mustChangePassword) return const ChangePasswordView();
        if (user.isAdmin) return const AdminHomeView();
        if (user.isSupervisor) return const SupervisorHomeView();
        return const CiudadanoHomeView();
    }
  }
}

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const InstitutionalLogoWidget(type: LogoType.escudo, height: 120, width: 120),
            const SizedBox(height: 20),
            Text(AppConstants.appName, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(AppConstants.institucion, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
