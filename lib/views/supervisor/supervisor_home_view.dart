import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../models/institucional_config_model.dart';
import '../../models/reporte_ciudadano.dart';
import '../../models/tramite_model.dart';
import '../../services/firestore_service.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/institutional_logo_widget.dart';
import '../admin/dashboard_view.dart';

/// Inicio del rol Supervisor: solo lectura (dashboard, trámites y reportes).
class SupervisorHomeView extends StatefulWidget {
  const SupervisorHomeView({super.key});

  @override
  State<SupervisorHomeView> createState() => _SupervisorHomeViewState();
}

class _SupervisorHomeViewState extends State<SupervisorHomeView> {
  int _index = 0;
  static const _titulos = ['Resumen general', 'Trámites', 'Reportes'];

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    return ChangeNotifierProvider(
      create: (c) => DashboardViewModel(c.read<FirestoreService>())..start(),
      child: Scaffold(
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
              Expanded(child: Text(_titulos[_index], overflow: TextOverflow.ellipsis)),
            ],
          ),
          actions: const [ThemeToggleButton(), LogoutButton()],
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Row(
                children: [
                  Icon(Icons.visibility_outlined, size: 18, color: Theme.of(context).colorScheme.onPrimaryContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${user?.nombre ?? 'Supervisor'} · Modo consulta (solo lectura)',
                      style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onPrimaryContainer),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _index,
                children: const [DashboardBody(), _TramitesLectura(), _ReportesLectura()],
              ),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Resumen'),
            NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: 'Trámites'),
            NavigationDestination(icon: Icon(Icons.report_outlined), selectedIcon: Icon(Icons.report), label: 'Reportes'),
          ],
        ),
      ),
    );
  }
}

class _TramitesLectura extends StatefulWidget {
  const _TramitesLectura();

  @override
  State<_TramitesLectura> createState() => _TramitesLecturaState();
}

class _TramitesLecturaState extends State<_TramitesLectura> {
  String _filtro = 'todos';
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();
    if (vm.loading) return const LoadingState();
    final q = _q.toLowerCase();
    final list = vm.todosLosTramites
        .where((t) => _filtro == 'todos' || t.estatus == _filtro)
        .where((t) =>
            q.isEmpty ||
            t.folio.toLowerCase().contains(q) ||
            t.tipo.toLowerCase().contains(q) ||
            t.ownerEmail.toLowerCase().contains(q))
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar folio, tipo o correo'),
            onChanged: (v) => setState(() => _q = v),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              for (final f in ['todos', ...TramiteEstatus.todos])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f == 'todos' ? 'Todos' : TramiteEstatus.label(f)),
                    selected: _filtro == f,
                    onSelected: (_) => setState(() => _filtro = f),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const EmptyState(icon: Icons.assignment_outlined, message: 'Sin trámites con este filtro.')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final t = list[i];
                    return Card(
                      child: ListTile(
                        title: Text('${t.folio} · ${t.tipo}'),
                        subtitle: Text(
                          '${t.ownerEmail}\n${t.dependencia} · ${AppUtils.fecha(t.fechaSolicitud)}'
                          '${t.observaciones.isNotEmpty ? '\n${t.observaciones}' : ''}',
                        ),
                        isThreeLine: true,
                        trailing: StatusChip(label: TramiteEstatus.label(t.estatus), color: TramiteEstatus.color(t.estatus)),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ReportesLectura extends StatefulWidget {
  const _ReportesLectura();

  @override
  State<_ReportesLectura> createState() => _ReportesLecturaState();
}

class _ReportesLecturaState extends State<_ReportesLectura> {
  String _filtro = 'todos';

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();
    if (vm.loading) return const LoadingState();
    const filtros = [
      'todos',
      ReporteEstatus.pendiente,
      ReporteEstatus.enProceso,
      ReporteEstatus.resuelto,
      ReporteEstatus.cancelado,
    ];
    final list = vm.todosLosReportes.where((r) => _filtro == 'todos' || r.estatus == _filtro).toList();
    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              for (final f in filtros)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f == 'todos' ? 'Todos' : ReporteEstatus.label(f)),
                    selected: _filtro == f,
                    onSelected: (_) => setState(() => _filtro = f),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const EmptyState(icon: Icons.inbox_outlined, message: 'Sin reportes con este filtro.')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final r = list[i];
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (r.fotoUrl.isNotEmpty) AppNetworkImage(url: r.fotoUrl, height: 130),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(r.titulo, style: const TextStyle(fontWeight: FontWeight.w700)),
                                    ),
                                    StatusChip(label: ReporteEstatus.label(r.estatus), color: ReporteEstatus.color(r.estatus)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text('${r.categoria} · ${AppUtils.fecha(r.createdAt, conHora: true)}',
                                    style: Theme.of(context).textTheme.bodySmall),
                                InfoRow(label: 'Ubicación', value: r.ubicacion, icon: Icons.place_outlined),
                                if (r.comentarioAdmin.isNotEmpty)
                                  InfoRow(label: 'Respuesta', value: r.comentarioAdmin, icon: Icons.comment_outlined),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
