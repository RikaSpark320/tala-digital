import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../models/predio_catastral.dart';
import '../../viewmodels/ciudadano_viewmodel.dart';
import '../../widgets/common_widgets.dart';

class MisPrediosView extends StatefulWidget {
  const MisPrediosView({super.key});

  @override
  State<MisPrediosView> createState() => _MisPrediosViewState();
}

class _MisPrediosViewState extends State<MisPrediosView> {
  late final Stream<List<PredioCatastral>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<CiudadanoViewModel>().misPredios;
  }

  Future<void> _pagar(PredioCatastral p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar pago'),
        content: Text(
          'Predio ${p.claveCatastral}\nTotal a pagar: ${AppUtils.mxn(p.total)}\n\n'
          'MODO PRUEBA: usa la tarjeta 4242 4242 4242 4242, cualquier fecha futura y CVC.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Pagar con tarjeta')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final err = await context.read<CiudadanoViewModel>().pagarPredio(p, Theme.of(context).brightness);
    if (!mounted) return;
    if (err == 'cancelado') {
      AppUtils.snack(context, 'Pago cancelado');
    } else if (err != null) {
      AppUtils.snack(context, err, error: true);
    } else {
      AppUtils.snack(context, '¡Pago exitoso! Tu predio ${p.claveCatastral} quedó al corriente.', exito: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final payingId = context.watch<CiudadanoViewModel>().payingId;
    return StreamBuilder<List<PredioCatastral>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) return ErrorState(error: snap.error);
        if (!snap.hasData) return const LoadingState();
        final list = snap.data!;
        if (list.isEmpty) {
          return const EmptyState(
            icon: Icons.home_work_outlined,
            message: 'No tienes predios vinculados.\nAcude a Catastro para asociarlos a tu cuenta.',
          );
        }
        final pendiente = list.where((p) => !p.pagado).fold<double>(0, (s, p) => s + p.total);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.account_balance_wallet_outlined, color: Theme.of(context).colorScheme.primary, size: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total pendiente de impuesto predial'),
                          Text(
                            AppUtils.mxn(pendiente),
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            for (final p in list)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              p.claveCatastral,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 0.5),
                            ),
                          ),
                          StatusChip(
                            label: p.pagado ? 'Pagado' : 'Pendiente',
                            color: p.pagado ? AppColors.exito : AppColors.pendiente,
                            icon: p.pagado ? Icons.check_circle : Icons.schedule,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('${p.direccion}, ${p.coloniaLocalidad}'),
                      const Divider(height: 20),
                      InfoRow(label: 'Superficie', value: '${p.superficie.toStringAsFixed(2)} m²'),
                      InfoRow(label: 'Periodos', value: p.periodos),
                      InfoRow(label: 'Adeudo base', value: AppUtils.mxn(p.adeudoBase)),
                      InfoRow(label: 'Recargos', value: AppUtils.mxn(p.recargos)),
                      const Divider(height: 16),
                      InfoRow(label: 'TOTAL', value: AppUtils.mxn(p.total), bold: true),
                      const SizedBox(height: 12),
                      if (p.pagado)
                        Text(
                          'Pagado el ${AppUtils.fecha(p.fechaPago, conHora: true)}\nReferencia: ${p.referenciaPago}',
                          style: Theme.of(context).textTheme.bodySmall,
                        )
                      else
                        FilledButton.icon(
                          onPressed: payingId != null ? null : () => _pagar(p),
                          icon: payingId == p.id
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.credit_card),
                          label: Text(payingId == p.id ? 'Procesando...' : 'Pagar ${AppUtils.mxn(p.total)}'),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
