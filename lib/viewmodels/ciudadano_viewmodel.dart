import 'package:flutter/material.dart';

import '../models/alerta_seguridad.dart';
import '../models/contrato_agua_model.dart';
import '../models/noticia_comunicado.dart';
import '../models/predio_catastral.dart';
import '../models/tramite_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/stripe_payment_service.dart';

class CiudadanoViewModel extends ChangeNotifier {
  CiudadanoViewModel(this._fs, this._auth, this._stripe);

  final FirestoreService _fs;
  final AuthService _auth;
  final StripePaymentService _stripe;

  String? _payingId;
  bool _consultando = false;
  String _lastAlertKey = '';

  String? get payingId => _payingId;
  bool get consultando => _consultando;

  String get _uid => _auth.currentUid;

  Stream<List<PredioCatastral>> get misPredios => _fs.prediosDeUsuario(_uid);
  Stream<List<TramiteModel>> get misTramites => _fs.tramitesDeUsuario(_uid);
  Stream<AlertaSeguridad> get alerta => _fs.alertaActual();
  Stream<List<NoticiaComunicado>> get noticias => _fs.noticias();

  /// Devuelve true solo la primera vez que se ve una alerta activa concreta.
  bool shouldShowAlert(AlertaSeguridad a) {
    if (!a.activa) return false;
    if (a.key == _lastAlertKey) return false;
    _lastAlertKey = a.key;
    return true;
  }

  Future<ContratoAgua?> consultarContrato(String numero) async {
    _consultando = true;
    notifyListeners();
    try {
      return await _fs.getContratoAgua(numero);
    } finally {
      _consultando = false;
      notifyListeners();
    }
  }

  /// Retorna null en éxito, 'cancelado' si el usuario cerró la hoja, o el error.
  Future<String?> pagarPredio(PredioCatastral p, Brightness brightness) async {
    _payingId = p.id;
    notifyListeners();
    try {
      final r = await _stripe.pay(
        amountMxn: p.total,
        concepto: 'Impuesto predial ${p.claveCatastral}',
        referencia: 'PREDIO:${p.id}',
        email: _auth.currentEmail,
        brightness: brightness,
      );
      if (r.cancelled) return 'cancelado';
      if (!r.success) return r.message;
      await _fs.marcarPredioPagado(p.id, r.paymentIntentId);
      return null;
    } catch (e) {
      return 'El pago se realizó pero no se pudo actualizar el predio: $e';
    } finally {
      _payingId = null;
      notifyListeners();
    }
  }

  Future<String?> pagarAgua(ContratoAgua c, Brightness brightness) async {
    _payingId = c.numeroContrato;
    notifyListeners();
    try {
      final r = await _stripe.pay(
        amountMxn: c.adeudo,
        concepto: 'Agua Potable de Tala - Contrato ${c.numeroContrato}',
        referencia: 'AGUA:${c.numeroContrato}',
        email: _auth.currentEmail,
        brightness: brightness,
      );
      if (r.cancelled) return 'cancelado';
      if (!r.success) return r.message;
      await _fs.marcarAguaPagada(c.numeroContrato, r.paymentIntentId);
      return null;
    } catch (e) {
      return 'El pago se realizó pero no se pudo actualizar el contrato: $e';
    } finally {
      _payingId = null;
      notifyListeners();
    }
  }
}
