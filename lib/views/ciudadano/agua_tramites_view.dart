import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../models/contrato_agua_model.dart';
import '../../models/tramite_model.dart';
import '../../viewmodels/ciudadano_viewmodel.dart';
import '../../widgets/common_widgets.dart';

class AguaTramitesView extends StatefulWidget {
  const AguaTramitesView({super.key});

  @override
  State<AguaTramitesView> createState() => _AguaTramitesViewState();
}

class _AguaTramitesViewState extends State<AguaTramitesView> {
  final _contrato = TextEditingController();
  ContratoAgua? _resultado;
  bool _buscado = false;
  String _filtroFolio = '';
  late final Stream<List<TramiteModel>> _tramites;

  @override
  void initState() {
    super.initState();
    _tramites = context.read<CiudadanoViewModel>().misTramites;
  }

  @override
  void dispose() {
    _contrato.dispose();
    super.dispose();
  }

  Future<void> _consultar() async {
    final numero = _contrato.text.trim();
    if (numero.isEmpty) {
      AppUtils.snack(context, 'Ingresa tu número de contrato', error: true);
      return;
    }
    FocusScope.of(context).unfocus();
    try {
      final r = await context.read<CiudadanoViewModel>().consultarContrato(numero);
      if (!mounted) return;
      setState(() {
        _resultado = r;
        _buscado = true;
      });
    } catch (e) {
      if (mounted) AppUtils.snack(context, 'No se pudo consultar: $e', error: true);
    }
  }

  Future<void> _pagar(ContratoAgua c) async {
    final err = await context.read<CiudadanoViewModel>().pagarAgua(c, Theme.of(context).brightness);
    if (!mounted) return;
    if (err == 'cancelado') {
      AppUtils.snack(context, 'Pago cancelado');
      return;
    }
    if (err != null) {
      AppUtils.snack(context, err, error: true);
      return;
    }
    AppUtils.snack(context, '¡Pago de agua realizado con éxito!', exito: true);
    await _consultar();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CiudadanoViewModel>();
    final c = _resultado;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionTitle('Agua Potable de Tala'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Consulta tu adeudo por número de contrato'),
                const SizedBox(height: 10),
                TextField(
                  controller: _contrato,
                  textCapitalization: TextCapitalization.characters,
                  onSubmitted: (_) => _consultar(),
                  decoration: const InputDecoration(
                    labelText: 'Número de contrato',
                    hintText: 'Ej. AP-00123',
                    prefixIcon: Icon(Icons.water_drop_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: vm.consultando ? null : _consultar,
                  icon: vm.consultando
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.search),
                  label: const Text('Consultar'),
                ),
                if (_buscado && c == null)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text('No se encontró el contrato. Verifica el número en tu recibo.',
                        style: TextStyle(color: AppColors.emergencia)),
                  ),
                if (c != null) ...[
                  const Divider(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Contrato ${c.numeroContrato}',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      ),
                      StatusChip(
                        label: c.pagado ? 'Pagado' : 'Pendiente',
                        color: c.pagado ? AppColors.exito : AppColors.pendiente,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  InfoRow(label: 'Titular', value: c.titular),
                  InfoRow(label: 'Domicilio', value: c.direccion),
                  InfoRow(label: 'Periodos', value: c.periodos),
                  InfoRow(label: 'Adeudo', value: AppUtils.mxn(c.adeudo), bold: true),
                  const SizedBox(height: 12),
                  if (c.pagado)
                    Text('Pagado el ${AppUtils.fecha(c.fechaPago, conHora: true)}',
                        style: Theme.of(context).textTheme.bodySmall)
                  else
                    FilledButton.icon(
                      onPressed: vm.payingId != null ? null : () => _pagar(c),
                      icon: vm.payingId == c.numeroContrato
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.credit_card),
                      label: Text('Pagar ${AppUtils.mxn(c.adeudo)}'),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SectionTitle('Estatus de mis trámites'),
        TextField(
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Filtrar por folio o tipo'),
          onChanged: (v) => setState(() => _filtroFolio = v.toLowerCase()),
        ),
        const SizedBox(height: 8),
        StreamBuilder<List<TramiteModel>>(
          stream: _tramites,
          builder: (context, snap) {
            if (snap.hasError) return ErrorState(error: snap.error);
            if (!snap.hasData) return const LoadingState();
            final list = snap.data!
                .where((t) =>
                    _filtroFolio.isEmpty ||
                    t.folio.toLowerCase().contains(_filtroFolio) ||
                    t.tipo.toLowerCase().contains(_filtroFolio))
                .toList();
            if (list.isEmpty) {
              return const EmptyState(icon: Icons.assignment_outlined, message: 'No tienes trámites registrados.');
            }
            return Column(
              children: list
                  .map((t) => Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(t.tipo, style: const TextStyle(fontWeight: FontWeight.w700)),
                                  ),
                                  StatusChip(label: TramiteEstatus.label(t.estatus), color: TramiteEstatus.color(t.estatus)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              InfoRow(label: 'Folio', value: t.folio),
                              InfoRow(label: 'Dependencia', value: t.dependencia),
                              InfoRow(label: 'Solicitud', value: AppUtils.fecha(t.fechaSolicitud)),
                              if (t.observaciones.isNotEmpty) InfoRow(label: 'Observaciones', value: t.observaciones),
                            ],
                          ),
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
