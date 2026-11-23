import 'package:flutter/material.dart';

/// Paleta institucional (Grises + Naranjas) del Gobierno Municipal de Tala.
class AppColors {
  AppColors._();

  // Naranjas
  static const naranjaPrincipal = Color(0xFFE65100); // primary (claro)
  static const naranjaVibrante = Color(0xFFFF6D00); // badges / activos
  static const naranjaAmbar = Color(0xFFFF8F00); // primary (oscuro)
  static const naranjaSuave = Color(0xFFFFE0B2); // primaryContainer (claro)
  static const naranjaProfundo = Color(0xFF4E2600); // primaryContainer (oscuro)

  // Grises pizarra
  static const grisPizarra = Color(0xFF37474F); // secondary
  static const grisMedio = Color(0xFF546E7A); // subtítulos / íconos

  // Fondos y superficies
  static const fondoClaro = Color(0xFFF4F5F7);
  static const superficieClara = Color(0xFFFFFFFF);
  static const bordeClaro = Color(0xFFCFD8DC);
  static const fondoOscuro = Color(0xFF121417);
  static const superficieOscura = Color(0xFF1E2227);
  static const bordeOscuro = Color(0xFF37474F);

  // Semánticos
  static const emergencia = Color(0xFFD32F2F);
  static const exito = Color(0xFF2E7D32);
  static const pendiente = Color(0xFFF57C00);

  static const textoClaro = Color(0xFF1C1F23);
  static const textoOscuro = Color(0xFFECEFF1);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.naranjaPrincipal,
      onPrimary: Colors.white,
      primaryContainer: AppColors.naranjaSuave,
      onPrimaryContainer: AppColors.naranjaProfundo,
      secondary: AppColors.grisPizarra,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.bordeClaro,
      onSecondaryContainer: AppColors.grisPizarra,
      tertiary: AppColors.grisMedio,
      onTertiary: Colors.white,
      error: AppColors.emergencia,
      onError: Colors.white,
      surface: AppColors.superficieClara,
      onSurface: AppColors.textoClaro,
      onSurfaceVariant: AppColors.grisMedio,
      outline: AppColors.bordeClaro,
      outlineVariant: AppColors.bordeClaro,
      surfaceContainerHighest: Color(0xFFECEFF1),
    );
    return _build(
      scheme: scheme,
      scaffold: AppColors.fondoClaro,
      appBarBg: AppColors.naranjaPrincipal,
      appBarFg: Colors.white,
      navBg: AppColors.grisPizarra,
      navFg: Colors.white,
      navIndicator: AppColors.naranjaPrincipal,
      border: AppColors.bordeClaro,
    );
  }

  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.naranjaAmbar,
      onPrimary: Color(0xFF1E1000),
      primaryContainer: AppColors.naranjaProfundo,
      onPrimaryContainer: AppColors.naranjaSuave,
      secondary: AppColors.grisMedio,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.grisPizarra,
      onSecondaryContainer: AppColors.textoOscuro,
      tertiary: AppColors.naranjaVibrante,
      onTertiary: Colors.black,
      error: Color(0xFFEF5350),
      onError: Colors.white,
      surface: AppColors.superficieOscura,
      onSurface: AppColors.textoOscuro,
      onSurfaceVariant: Color(0xFFB0BEC5),
      outline: AppColors.bordeOscuro,
      outlineVariant: AppColors.bordeOscuro,
      surfaceContainerHighest: Color(0xFF2A3038),
    );
    return _build(
      scheme: scheme,
      scaffold: AppColors.fondoOscuro,
      appBarBg: AppColors.superficieOscura,
      appBarFg: AppColors.naranjaAmbar,
      navBg: AppColors.superficieOscura,
      navFg: AppColors.textoOscuro,
      navIndicator: AppColors.naranjaVibrante,
      border: AppColors.bordeOscuro,
    );
  }

  static ThemeData _build({
    required ColorScheme scheme,
    required Color scaffold,
    required Color appBarBg,
    required Color appBarFg,
    required Color navBg,
    required Color navFg,
    required Color navIndicator,
    required Color border,
  }) {
    final radius = BorderRadius.circular(14);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      appBarTheme: AppBarTheme(
        backgroundColor: appBarBg,
        foregroundColor: appBarFg,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: appBarFg,
          fontSize: 19,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: border),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBg,
        indicatorColor: navIndicator,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? Colors.white : navFg.withValues(alpha: 0.8),
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: navFg,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(46),
          shape: RoundedRectangleBorder(borderRadius: radius),
          side: BorderSide(color: scheme.primary),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: border)),
        enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: border)),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide(color: border),
      ),
      dividerTheme: DividerThemeData(color: border),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
