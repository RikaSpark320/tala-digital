import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;

import '../core/app_theme.dart';
import '../core/constants.dart';

class PaymentResult {
  final bool success;
  final bool cancelled;
  final String paymentIntentId;
  final String message;

  const PaymentResult._(this.success, this.cancelled, this.paymentIntentId, this.message);

  factory PaymentResult.ok(String id) => PaymentResult._(true, false, id, 'Pago realizado correctamente');
  factory PaymentResult.cancelled() => const PaymentResult._(false, true, '', 'Pago cancelado por el usuario');
  factory PaymentResult.error(String msg) => PaymentResult._(false, false, '', msg);
}

/// Pagos con Stripe en MODO PRUEBA.
/// El PaymentIntent se genera en el servidor local `server_stripe/server_stripe.js`.
class StripePaymentService {
  static bool _ready = false;
  static String _initError = '';

  static String get _backendUrl => (dotenv.maybeGet('STRIPE_BACKEND_URL') ?? 'http://10.0.2.2:4242').trim();
  static String get _merchant => dotenv.maybeGet('STRIPE_MERCHANT_NAME') ?? AppConstants.institucion;

  static Future<void> init() async {
    try {
      final key = dotenv.maybeGet('STRIPE_PUBLISHABLE_KEY') ?? '';
      if (!key.startsWith('pk_test_')) {
        _initError = 'Configura STRIPE_PUBLISHABLE_KEY (pk_test_...) en el archivo .env';
        return;
      }
      Stripe.publishableKey = key;
      Stripe.merchantIdentifier = 'merchant.mx.gob.tala';
      await Stripe.instance.applySettings();
      _ready = true;
    } catch (e) {
      _initError = 'No fue posible inicializar Stripe: $e';
    }
  }

  /// Cobra [amountMxn] pesos. Devuelve el resultado con el ID del PaymentIntent (pi_...).
  Future<PaymentResult> pay({
    required double amountMxn,
    required String concepto,
    required String referencia,
    required String email,
    required Brightness brightness,
  }) async {
    if (!_ready) return PaymentResult.error(_initError.isEmpty ? 'Stripe no está inicializado' : _initError);
    if (amountMxn < AppConstants.montoMinimoMxn) {
      return PaymentResult.error('El monto mínimo para pago con tarjeta es \$10.00 MXN');
    }

    try {
      // 1. Crear PaymentIntent en el servidor local
      final resp = await http
          .post(
            Uri.parse('$_backendUrl/create-payment-intent'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'amount': (amountMxn * 100).round(), // centavos
              'concepto': concepto,
              'referencia': referencia,
              'email': email,
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (resp.statusCode != 200) {
        final body = _safeJson(resp.body);
        return PaymentResult.error('Servidor de pagos: ${body['error'] ?? 'HTTP ${resp.statusCode}'}');
      }
      final data = _safeJson(resp.body);
      final clientSecret = data['clientSecret'] as String?;
      final paymentIntentId = data['paymentIntentId'] as String?;
      if (clientSecret == null || paymentIntentId == null) {
        return PaymentResult.error('Respuesta inválida del servidor de pagos');
      }

      // 2. Configurar y mostrar la hoja de pago
      final dark = brightness == Brightness.dark;
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: _merchant,
          style: dark ? ThemeMode.dark : ThemeMode.light,
          billingDetails: BillingDetails(email: email),
          appearance: PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(
              primary: dark ? AppColors.naranjaAmbar : AppColors.naranjaPrincipal,
            ),
          ),
        ),
      );
      await Stripe.instance.presentPaymentSheet();

      // 3. Verificar con el servidor que el pago quedó "succeeded"
      final ok = await _verify(paymentIntentId);
      if (!ok) return PaymentResult.error('El pago no se confirmó. Intenta de nuevo.');
      return PaymentResult.ok(paymentIntentId);
    } on StripeException catch (e) {
      if (e.error.code == FailureCode.Canceled) return PaymentResult.cancelled();
      return PaymentResult.error(e.error.localizedMessage ?? e.error.message ?? 'Error de Stripe');
    } catch (e) {
      return PaymentResult.error(
        'No se pudo conectar al servidor de pagos ($_backendUrl). '
        '¿Está corriendo server_stripe.js? Detalle: $e',
      );
    }
  }

  Future<bool> _verify(String paymentIntentId) async {
    try {
      final resp = await http
          .get(Uri.parse('$_backendUrl/payment-intent/$paymentIntentId'))
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) return false;
      return _safeJson(resp.body)['status'] == 'succeeded';
    } catch (_) {
      return false;
    }
  }

  Map<String, dynamic> _safeJson(String body) {
    try {
      final v = jsonDecode(body);
      return v is Map<String, dynamic> ? v : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }
}
