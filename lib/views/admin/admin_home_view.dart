import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/routes.dart';
import '../../models/alerta_seguridad.dart';
import '../../models/institucional_config_model.dart';
import '../../models/reporte_ciudadano.dart';
import '../../viewmodels/admin_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/institutional_logo_widget.dart';

class AdminHomeView extends StatefulWidget {
  const AdminHomeView({super.key});

  @override
  State<AdminHomeView> createState() => _AdminHomeViewState();
}

class _AdminHomeViewState extends State<AdminHomeView> {
  late final Stream<AlertaSeguridad> _alerta;
  late final Stream<List<ReporteCiudadano>> _reportes;

  @override
  void initState() {
    super.initState();
    final vm = context.read<AdminViewModel>();
    _alerta = vm.alerta;
    _reportes = vm.reportes;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 8,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
              child: const InstitutionalLogoWidget(type: LogoType.logoAdmin, height: 34, width: 34),
            ),
            const SizedBox(width: 10),
            const Expanded(child: Text('Panel de Superusuario', overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: const [ThemeToggleButton(), LogoutButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const InstitutionalLogoWidget(type: LogoType.escudo, height: 56, width: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bienvenido(a), ${user?.nombre ?? 'Administrador'}',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        Text(user?.email ?? '', style: TextStyle(color: scheme.onSurfaceVariant)),
                        const SizedBox(height: 4),
                        const StatusChip(label: 'ADMIN', color: AppColors.naranjaVibrante, icon: Icons.verified_user),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          StreamBuilder<AlertaSeguridad>(
            stream: _alerta,
            builder: (context, snap) {
              final a = snap.data;
              if (a == null || !a.activa) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Card(
                  color: AppColors.emergencia.withValues(alpha: 0.12),
                  child: ListTile(
                    leading: const Icon(Icons.warning_amber_rounded, color: AppColors.emergencia),
                    title: Text('Alerta activa: ${a.titulo}'),
                    subtitle: Text(a.nivel),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pushNamed(context, AppRoutes.adminNoticiasAlertas),
                  ),
                ),
              );
            },
          ),
          const SectionTitle('Gestión municipal'),
          StreamBuilder<List<ReporteCiudadano>>(
            stream: _reportes,
            builder: (context, snap) {
              final pendientes =
                  (snap.data ?? const <ReporteCiudadano>[]).where((r) => r.estatus == ReporteEstatus.pendiente).length;
              return GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 6,
                crossAxisSpacing: 10,
                childAspectRatio: 1.25,
                children: [
                  MenuTile(
                    icon: Icons.palette_outlined,
                    label: 'Identidad Institucional / Logotipos',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.adminBranding),
                  ),
                  MenuTile(
                    icon: Icons.person_add_alt_1_outlined,
                    label: 'Alta de Ciudadanos',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.adminAlta),
                  ),
                  MenuTile(
                    icon: Icons.home_work_outlined,
                    label: 'Gestión Catastral (Predios)',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.adminPredios),
                  ),
                  MenuTile(
                    icon: Icons.apartment_outlined,
                    label: 'Dependencias de Gobierno',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.adminDependencias),
                  ),
                  MenuTile(
                    icon: Icons.report_problem_outlined,
                    label: 'Reportes Ciudadanos',
                    badge: pendientes > 0 ? '$pendientes' : null,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.adminReportes),
                  ),
                  MenuTile(
                    icon: Icons.campaign_outlined,
                    label: 'Comunicados y Alertas',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.adminNoticiasAlertas),
                  ),
                  MenuTile(
                    icon: Icons.water_drop_outlined,
                    label: 'Agua Potable y Trámites',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.adminAguaTramites),
                  ),
                  MenuTile(
                    icon: Icons.fact_check_outlined,
                    label: 'Bitácora de Auditoría',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.adminAudit),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
