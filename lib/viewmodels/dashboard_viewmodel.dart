import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/contrato_agua_model.dart';
import '../models/predio_catastral.dart';
import '../models/reporte_ciudadano.dart';
import '../models/tramite_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

enum PeriodoDashboard {
  hoy('Hoy', 1),
  semana('7 días', 7),
  mes('30 días', 30),
  todo('Todo', 0);

  const PeriodoDashboard(this.label, this.dias);
  final String label;
  final int dias;
}

class PagoReciente {
  final String concepto;
  final String detalle;
  final double monto;
  final DateTime? fecha;
  const PagoReciente(this.concepto, this.detalle, this.monto, this.fecha);
}

/// Estadísticas en tiempo real para Administrador y Supervisor.
/// Escucha 5 colecciones y recalcula los indicadores en el cliente.
class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel(this._fs);

  final FirestoreService _fs;
  final List<StreamSubscription<dynamic>> _subs = [];

  List<UserModel> _ciudadanos = const [];
  List<TramiteModel> _tramites = const [];
  List<ReporteCiudadano> _reportes = const [];
  List<PredioCatastral> _predios = const [];
  List<ContratoAgua> _contratos = const [];
  final Set<String> _recibidos = {};
  String? _error;
  PeriodoDashboard _periodo = PeriodoDashboard.mes;

  bool get loading => _recibidos.length < 5 && _error == null;
  String? get error => _error;
  PeriodoDashboard get periodo => _periodo;

  List<TramiteModel> get todosLosTramites => _tramites;
  List<ReporteCiudadano> get todosLosReportes => _reportes;

  void start() {
    if (_subs.isNotEmpty) return;
    void onErr(Object e) {
      _error = e.toString();
      notifyListeners();
    }

    void mark(String k) {
      _recibidos.add(k);
      notifyListeners();
    }

    _subs.add(_fs.ciudadanos().listen((v) {
      _ciudadanos = v;
      mark('ciudadanos');
    }, onError: onErr));
    _subs.add(_fs.todosLosTramites().listen((v) {
      _tramites = v;
      mark('tramites');
    }, onError: onErr));
    _subs.add(_fs.todosLosReportes().listen((v) {
      _reportes = v;
      mark('reportes');
    }, onError: onErr));
    _subs.add(_fs.todosLosPredios().listen((v) {
      _predios = v;
      mark('predios');
    }, onError: onErr));
    _subs.add(_fs.contratosAgua().listen((v) {
      _contratos = v;
      mark('agua');
    }, onError: onErr));
  }

  void setPeriodo(PeriodoDashboard p) {
    _periodo = p;
    notifyListeners();
  }

  bool _enPeriodo(DateTime? d) {
    if (_periodo == PeriodoDashboard.todo) return true;
    if (d == null) return false;
    final now = DateTime.now();
    if (_periodo == PeriodoDashboard.hoy) {
      return d.year == now.year && d.month == now.month && d.day == now.day;
    }
    return d.isAfter(now.subtract(Duration(days: _periodo.dias)));
  }

  // ----------------------------------------------------------- Ciudadanos
  int get totalCiudadanos => _ciudadanos.length;
  int get nuevosCiudadanos => _ciudadanos.where((u) => _enPeriodo(u.createdAt)).length;
  int get ciudadanosSinActivar => _ciudadanos.where((u) => u.mustChangePassword).length;

  // ----------------------------------------------------------- Trámites
  List<TramiteModel> get tramitesPeriodo => _tramites.where((t) => _enPeriodo(t.fechaSolicitud)).toList();

  int get tramitesEnCurso => _tramites
      .where((t) => t.estatus == TramiteEstatus.recibido || t.estatus == TramiteEstatus.enRevision)
      .length;

  Map<String, int> get tramitesPorEstatus {
    final m = {for (final s in TramiteEstatus.todos) s: 0};
    for (final t in tramitesPeriodo) {
      m[t.estatus] = (m[t.estatus] ?? 0) + 1;
    }
    return m;
  }

  Map<String, int> get tramitesPorTipo => _contar(tramitesPeriodo.map((t) => t.tipo));
  Map<String, int> get tramitesPorDependencia => _contar(tramitesPeriodo.map((t) => t.dependencia));

  // ----------------------------------------------------------- Reportes
  List<ReporteCiudadano> get reportesPeriodo => _reportes.where((r) => _enPeriodo(r.createdAt)).toList();

  int get reportesPendientes => _reportes.where((r) => r.estatus == ReporteEstatus.pendiente).length;

  Map<String, int> get reportesPorEstatus {
    const orden = [
      ReporteEstatus.pendiente,
      ReporteEstatus.enProceso,
      ReporteEstatus.resuelto,
      ReporteEstatus.cancelado,
    ];
    final m = {for (final s in orden) s: 0};
    for (final r in reportesPeriodo) {
      m[r.estatus] = (m[r.estatus] ?? 0) + 1;
    }
    return m;
  }

  Map<String, int> get reportesPorCategoria => _contar(reportesPeriodo.map((r) => r.categoria));

  /// % de reportes del periodo ya resueltos (sin contar cancelados).
  double get tasaResolucion {
    final validos = reportesPeriodo.where((r) => r.estatus != ReporteEstatus.cancelado).toList();
    if (validos.isEmpty) return 0;
    return validos.where((r) => r.estatus == ReporteEstatus.resuelto).length / validos.length;
  }

  // ----------------------------------------------------------- Recaudación
  double get recaudadoPredial =>
      _predios.where((p) => p.pagado && _enPeriodo(p.fechaPago)).fold(0.0, (s, p) => s + p.total);

  double get recaudadoAgua =>
      _contratos.where((c) => c.pagado && _enPeriodo(c.fechaPago)).fold(0.0, (s, c) => s + c.adeudo);

  double get recaudadoTotal => recaudadoPredial + recaudadoAgua;

  double get porCobrarPredial => _predios.where((p) => !p.pagado).fold(0.0, (s, p) => s + p.total);
  double get porCobrarAgua => _contratos.where((c) => !c.pagado).fold(0.0, (s, c) => s + c.adeudo);

  int get prediosPagados => _predios.where((p) => p.pagado).length;
  int get totalPredios => _predios.length;
  double get tasaPagoPredial => _predios.isEmpty ? 0 : prediosPagados / _predios.length;

  List<PagoReciente> get pagosRecientes {
    final list = <PagoReciente>[
      for (final p in _predios.where((p) => p.pagado))
        PagoReciente('Predial ${p.claveCatastral}', p.ownerEmail, p.total, p.fechaPago),
      for (final c in _contratos.where((c) => c.pagado))
        PagoReciente('Agua ${c.numeroContrato}', c.titular, c.adeudo, c.fechaPago),
    ]..sort((a, b) => (b.fecha ?? DateTime(1970)).compareTo(a.fecha ?? DateTime(1970)));
    return list.take(6).toList();
  }

  Map<String, int> _contar(Iterable<String> items) {
    final m = <String, int>{};
    for (final i in items) {
      final k = i.isEmpty ? 'Sin dato' : i;
      m[k] = (m[k] ?? 0) + 1;
    }
    final entries = m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(entries);
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
