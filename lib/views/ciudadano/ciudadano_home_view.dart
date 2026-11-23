import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/utils.dart';
import '../../models/alerta_seguridad.dart';
import '../../models/institucional_config_model.dart';
import '../../models/noticia_comunicado.dart';
import '../../services/notification_service.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/ciudadano_viewmodel.dart';
import '../../widgets/alerta_dialog.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/institutional_logo_widget.dart';
import 'agua_tramites_view.dart';
import 'directorio_view.dart';
import 'mis_predios_view.dart';
import 'reportes_view.dart';

/// Dashboard del ciudadano titular con navegación inferior.
class CiudadanoHomeView extends StatefulWidget {
  const CiudadanoHomeView({super.key});

  @override
  State<CiudadanoHomeView> createState() => _CiudadanoHomeViewState();
}

class _CiudadanoHomeViewState extends State<CiudadanoHomeView> {
  int _index = 0;
  StreamSubscription<AlertaSeguridad>? _alertaSub;

  static const _titulos = ['Tala Digital', 'Mis Predios', 'Mis Reportes', 'Directorio', 'Agua y Trámites'];

  @override
  void initState() {
    super.initState();
    final vm = context.read<CiudadanoViewModel>();
    // Pop-up automático de Alerta de Seguridad (Protección Civil / Seguridad Pública)
    _alertaSub = vm.alerta.listen(
      (a) {
        if (!mounted || !vm.shouldShowAlert(a)) return;
        NotificationService.instance.show(title: '⚠ ${a.nivel}: ${a.titulo}', body: a.mensaje);
        showAlertaSeguridadDialog(context, a);
      },
      onError: (Object e) => debugPrint('Error alerta: $e'),
    );
  }

  @override
  void dispose() {
    _alertaSub?.cancel();
    super.dispose();
  }

  void _goTo(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titulos[_index]),
        actions: [
          IconButton(
            tooltip: 'Noticias y mensajes',
            icon: const Icon(Icons.campaign_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.noticias),
          ),
          const ThemeToggleButton(),
          const LogoutButton(),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: [
          _InicioTab(onNavigate: _goTo),
          const MisPrediosView(),
          const ReportesView(),
          const DirectorioView(),
          const AguaTramitesView(),
        ],
      ),
      floatingActionButton: _index == 2
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.reporteForm),
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Nuevo reporte'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.home_work_outlined), selectedIcon: Icon(Icons.home_work), label: 'Predios'),
          NavigationDestination(icon: Icon(Icons.report_outlined), selectedIcon: Icon(Icons.report), label: 'Reportes'),
          NavigationDestination(icon: Icon(Icons.apartment_outlined), selectedIcon: Icon(Icons.apartment), label: 'Directorio'),
          NavigationDestination(icon: Icon(Icons.water_drop_outlined), selectedIcon: Icon(Icons.water_drop), label: 'Agua'),
        ],
      ),
    );
  }
}

class _InicioTab extends StatefulWidget {
  const _InicioTab({required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  State<_InicioTab> createState() => _InicioTabState();
}

class _InicioTabState extends State<_InicioTab> {
  late final Stream<AlertaSeguridad> _alerta;
  late final Stream<List<NoticiaComunicado>> _noticias;

  @override
  void initState() {
    super.initState();
    final vm = context.read<CiudadanoViewModel>();
    _alerta = vm.alerta;
    _noticias = vm.noticias;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            color: scheme.primaryContainer,
            height: 140,
            width: double.infinity,
            child: const InstitutionalLogoWidget(
              type: LogoType.bannerPresidencia,
              height: 140,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            const InstitutionalLogoWidget(type: LogoType.escudo, height: 48, width: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hola, ${user?.nombre.split(' ').first ?? 'ciudadano'}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  Text('Gobierno Municipal de Tala, Jalisco', style: TextStyle(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
        StreamBuilder<AlertaSeguridad>(
          stream: _alerta,
          builder: (context, snap) {
            final a = snap.data;
            if (a == null || !a.activa) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 14),
              child: AlertaBanner(alerta: a, onTap: () => showAlertaSeguridadDialog(context, a)),
            );
          },
        ),
        const SectionTitle('Servicios en línea'),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8,
          childAspectRatio: 0.95,
          children: [
            MenuTile(icon: Icons.payments_outlined, label: 'Pagar predial', onTap: () => widget.onNavigate(1)),
            MenuTile(icon: Icons.add_a_photo_outlined, label: 'Reportar', onTap: () => widget.onNavigate(2)),
            MenuTile(icon: Icons.apartment_outlined, label: 'Dependencias', onTap: () => widget.onNavigate(3)),
            MenuTile(icon: Icons.water_drop_outlined, label: 'Agua potable', onTap: () => widget.onNavigate(4)),
            MenuTile(icon: Icons.assignment_outlined, label: 'Mis trámites', onTap: () => widget.onNavigate(4)),
            MenuTile(
              icon: Icons.campaign_outlined,
              label: 'Noticias',
              onTap: () => Navigator.pushNamed(context, AppRoutes.noticias),
            ),
          ],
        ),
        SectionTitle(
          'Mensajes de Presidencia',
          trailing: TextButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.noticias),
            child: const Text('Ver todo'),
          ),
        ),
        StreamBuilder<List<NoticiaComunicado>>(
          stream: _noticias,
          builder: (context, snap) {
            if (snap.hasError) return ErrorState(error: snap.error);
            if (!snap.hasData) return const LoadingState();
            final list = snap.data!.take(3).toList();
            if (list.isEmpty) {
              return const EmptyState(icon: Icons.campaign_outlined, message: 'Aún no hay comunicados oficiales.');
            }
            return Column(
              children: list
                  .map((n) => Card(
                        child: ListTile(
                          leading: Icon(
                            n.tipo == NoticiaTipo.presidencia ? Icons.account_balance : Icons.newspaper,
                            color: scheme.primary,
                          ),
                          title: Text(n.titulo, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(n.contenido, maxLines: 2, overflow: TextOverflow.ellipsis),
                          trailing: Text(AppUtils.fecha(n.fecha), style: Theme.of(context).textTheme.bodySmall),
                          onTap: () => Navigator.pushNamed(context, AppRoutes.noticias),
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
