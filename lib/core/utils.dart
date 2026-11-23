import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_theme.dart';

class AppUtils {
  AppUtils._();

  static final _mxn = NumberFormat.currency(locale: 'es_MX', symbol: r'$', decimalDigits: 2);

  static String mxn(double value) => '${_mxn.format(value)} MXN';

  static String fecha(DateTime? d, {bool conHora = false}) {
    if (d == null) return '—';
    return DateFormat(conHora ? "d MMM yyyy, HH:mm" : 'd MMM yyyy', 'es_MX').format(d);
  }

  static void snack(BuildContext context, String msg, {bool error = false, bool exito = false}) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: error
              ? AppColors.emergencia
              : exito
                  ? AppColors.exito
                  : null,
        ),
      );
  }

  /// Contraseña temporal legible de 10 caracteres (letras + números + símbolo).
  static String generarPasswordTemporal() {
    const letras = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz';
    const numeros = '23456789';
    final r = Random.secure();
    final buf = StringBuffer('Tala');
    for (var i = 0; i < 3; i++) {
      buf.write(letras[r.nextInt(letras.length)]);
    }
    for (var i = 0; i < 3; i++) {
      buf.write(numeros[r.nextInt(numeros.length)]);
    }
    buf.write('!');
    return buf.toString();
  }

  static String folio(String prefijo) {
    final now = DateTime.now();
    final r = Random().nextInt(9000) + 1000;
    return '$prefijo-${now.year}${now.month.toString().padLeft(2, '0')}-$r';
  }

  static double parseDouble(String s) => double.tryParse(s.replaceAll(',', '').trim()) ?? 0;
}

class Validators {
  Validators._();

  static final _emailRe = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  static String? requerido(String? v) => (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Ingresa un correo';
    if (!_emailRe.hasMatch(v.trim())) return 'Correo no válido';
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.length < 8) return 'Mínimo 8 caracteres';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Debe incluir al menos un número';
    if (!RegExp(r'[A-Za-z]').hasMatch(v)) return 'Debe incluir al menos una letra';
    return null;
  }

  static String? numero(String? v) {
    if (v == null || v.trim().isEmpty) return 'Campo obligatorio';
    if (double.tryParse(v.replaceAll(',', '').trim()) == null) return 'Número no válido';
    return null;
  }
}
