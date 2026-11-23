import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../models/audit_log_model.dart';
import '../../viewmodels/admin_viewmodel.dart';
import '../../widgets/common_widgets.dart';

class AuditLogView extends StatefulWidget {
  const AuditLogView({super.key});

  @override
  State<AuditLogView> createState() => _AuditLogViewState();
}

class _AuditLogViewState extends State<AuditLogView> {
  late final Stream<List<AuditLog>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<AdminViewModel>().auditLogs;
  }

  IconData _icon(String accion) {
    if (accion.contains('CIUDADANO')) return Icons.person_add_alt_1;
    if (accion.contains('PREDIO')) return Icons.home_work_outlined;
    if (accion.contains('LOGOTIPO')) return Icons.palette_outlined;
    if (accion.contains('DEPENDENCIA')) return Icons.apartment;
    if (accion.contains('ALERTA')) return Icons.warning_amber_rounded;
    if (accion.contains('REPORTE')) return Icons.report_problem_outlined;
    if (accion.contains('COMUNICADO')) return Icons.campaign_outlined;
    if (accion.contains('AGUA')) return Icons.water_drop_outlined;
    if (accion.contains('TRAMITE')) return Icons.assignment_outlined;
    return Icons.history;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bitácora de Auditoría')),
      body: StreamBuilder<List<AuditLog>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) return ErrorState(error: snap.error);
          if (!snap.hasData) return const LoadingState();
          final list = snap.data!;
          if (list.isEmpty) return const EmptyState(icon: Icons.history, message: 'Sin movimientos registrados.');
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final l = list[i];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(_icon(l.accion), color: Theme.of(context).colorScheme.primary),
                ),
                title: Text(l.accion.replaceAll('_', ' '), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                subtitle: Text('${l.detalle}\n${l.adminEmail} · ${AppUtils.fecha(l.fecha, conHora: true)}'),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }
}
