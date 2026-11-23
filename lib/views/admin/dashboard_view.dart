import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../models/reporte_ciudadano.dart';
import '../../models/tramite_model.dart';
import '../../services/firestore_service.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/stat_widgets.dart';

/// Pantalla del Administrador: crea su propio DashboardViewModel.
class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => DashboardViewModel(c.read<FirestoreService>())..start(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Dashboard de estadísticas')),
        body: const DashboardBody(),
      ),
    );
  }
}

/// Contenido del dashboard. Requiere un DashboardViewModel arriba en el árbol.
class DashboardBody extends StatelessWidget {
  const DashboardBody({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();
    if (vm.error != null) return ErrorState(error: vm.error);
    if (vm.loading) return const LoadingState();

    final scheme = Theme.of(context).colorScheme;
    final width = MediaQuery.of(context).size.width;
    final cols = width > 700 ? 4 : 2;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<PeriodoDashboard>(
          showSelectedIcon: false,
          segments: [
            for (final p in PeriodoDashboard.values) ButtonSegment(value: p, label: Text(p.label)),
          ],
          selected: {vm.periodo},
          onSelectionChanged: (s) => vm.setPeriodo(s.first),
        ),
        const SizedBox(height: 4),
        Text(
          'Los indicadores de trámites, reportes, recaudación y altas se filtran por periodo. '
          '"En curso", "pendientes" y "por cobrar" muestran el estado actual.',
          style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
        ),
        const SectionTitle('Resumen'),
        GridView.count(
          crossAxisCount: cols,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8,
          childAspectRatio: 1.35,
          children: [
            KpiCard(
              icon: Icons.payments_outlined,
              label: 'Recaudado (${vm.periodo.label.toLowerCase()})',
              value: AppUtils.mxn(vm.recaudadoTotal).replaceAll(' MXN', ''),
              subtitle: 'Predial + agua',
              color: AppColors.exito,
            ),
            KpiCard(
              icon: Icons.assignment_outlined,
              label: 'Trámites en curso',
              value: '${vm.tramitesEnCurso}',
              subtitle: '${vm.tramitesPeriodo.length} solicitados en el periodo',
            ),
            KpiCard(
              icon: Icons.report_problem_outlined,
              label: 'Reportes pendientes',
              value: '${vm.reportesPendientes}',
              subtitle: '${vm.reportesPeriodo.length} recibidos en el periodo',
              color: AppColors.pendiente,
            ),
            KpiCard(
              icon: Icons.people_alt_outlined,
              label: 'Ciudadanos registrados',
              value: '${vm.totalCiudadanos}',
              subtitle: '+${vm.nuevosCiudadanos} en el periodo · ${vm.ciudadanosSinActivar} sin activar',
              color: AppColors.grisMedio,
            ),
          ],
        ),

        // ------------------------------------------------ Trámites
        const SectionTitle('Trámites'),
        BarBreakdown(
          title: 'Trámites por estatus',
          items: [
            for (final e in vm.tramitesPorEstatus.entries)
              BarItem(TramiteEstatus.label(e.key), e.value, color: TramiteEstatus.color(e.key)),
          ],
        ),
        BarBreakdown(
          title: 'Trámites por tipo',
          items: [for (final e in vm.tramitesPorTipo.entries) BarItem(e.key, e.value)],
        ),
        BarBreakdown(
          title: 'Trámites por dependencia',
          items: [for (final e in vm.tramitesPorDependencia.entries) BarItem(e.key, e.value, color: AppColors.grisMedio)],
        ),

        // ------------------------------------------------ Reportes
        const SectionTitle('Reportes ciudadanos'),
        RateCard(
          title: 'Tasa de resolución',
          rate: vm.tasaResolucion,
          detail: 'Reportes del periodo resueltos (sin contar cancelados).',
          color: AppColors.exito,
        ),
        BarBreakdown(
          title: 'Reportes por estatus',
          items: [
            for (final e in vm.reportesPorEstatus.entries)
              BarItem(ReporteEstatus.label(e.key), e.value, color: ReporteEstatus.color(e.key)),
          ],
        ),
        BarBreakdown(
          title: 'Reportes por categoría',
          items: [for (final e in vm.reportesPorCategoria.entries) BarItem(e.key, e.value)],
        ),

        // ------------------------------------------------ Recaudación
        const SectionTitle('Recaudación'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                InfoRow(label: 'Predial cobrado (periodo)', value: AppUtils.mxn(vm.recaudadoPredial)),
                InfoRow(label: 'Agua potable cobrada (periodo)', value: AppUtils.mxn(vm.recaudadoAgua)),
                const Divider(height: 16),
                InfoRow(label: 'Total cobrado', value: AppUtils.mxn(vm.recaudadoTotal), bold: true),
                const SizedBox(height: 10),
                InfoRow(label: 'Predial por cobrar', value: AppUtils.mxn(vm.porCobrarPredial)),
                InfoRow(label: 'Agua por cobrar', value: AppUtils.mxn(vm.porCobrarAgua)),
              ],
            ),
          ),
        ),
        RateCard(
          title: 'Predios al corriente',
          rate: vm.tasaPagoPredial,
          detail: '${vm.prediosPagados} de ${vm.totalPredios} predios pagados.',
          color: AppColors.naranjaPrincipal,
        ),
        const SectionTitle('Pagos recientes'),
        if (vm.pagosRecientes.isEmpty)
          const EmptyState(icon: Icons.receipt_long_outlined, message: 'Aún no hay pagos registrados.')
        else
          Card(
            child: Column(
              children: [
                for (final p in vm.pagosRecientes)
                  ListTile(
                    leading: Icon(
                      p.concepto.startsWith('Agua') ? Icons.water_drop_outlined : Icons.home_work_outlined,
                      color: scheme.primary,
                    ),
                    title: Text(p.concepto),
                    subtitle: Text('${p.detalle}\n${AppUtils.fecha(p.fecha, conHora: true)}'),
                    isThreeLine: true,
                    trailing: Text(
                      AppUtils.mxn(p.monto).replaceAll(' MXN', ''),
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.exito),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}
