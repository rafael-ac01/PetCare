import 'package:flutter/material.dart';

class AppColors {
  static const Color azul = Color(0xFF244C66);
  static const Color menta = Color(0xFF65BFA6);
  static const Color amarillo = Color(0xFFF4C98B);
  static const Color fondo = Color(0xFFF4F6F8);
  static const Color tarjeta = Colors.white;
  static const Color texto = Color(0xFF1F2D3A);
  static const Color textoSuave = Color(0xFF6B7A89);
  static const Color error = Color(0xFFD9534F);

  static Color colorEstado(String estado) {
    switch (estado) {
      case 'Completada':
        return const Color(0xFF3FA68A);
      case 'Cancelada':
        return error;
      default:
        return const Color(0xFFE0A24A);
    }
  }
}

class AppTheme {
  static ThemeData get tema {
    final esquema = ColorScheme.fromSeed(
      seedColor: AppColors.azul,
      primary: AppColors.azul,
      secondary: AppColors.menta,
      tertiary: AppColors.amarillo,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor: AppColors.fondo,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.fondo,
        foregroundColor: AppColors.azul,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: AppColors.azul,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.azul,
        foregroundColor: Colors.white,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.menta.withAlpha(80),
      ),
    );
  }

  static BoxDecoration get decoracionTarjeta => BoxDecoration(
    color: AppColors.tarjeta,
    borderRadius: BorderRadius.circular(20),
    boxShadow: const [
      BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 4)),
    ],
  );

  static InputDecoration campo(
    String etiqueta, {
    IconData? icono,
    String? ayuda,
  }) {
    OutlineInputBorder borde(Color color, [double ancho = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: ancho),
        );

    return InputDecoration(
      labelText: etiqueta,
      hintText: ayuda,
      prefixIcon: icono == null ? null : Icon(icono, color: AppColors.azul),
      filled: true,
      fillColor: Colors.white,
      border: borde(const Color(0xFFE1E6EB)),
      enabledBorder: borde(const Color(0xFFE1E6EB)),
      focusedBorder: borde(AppColors.azul, 2),
      errorBorder: borde(AppColors.error),
      focusedErrorBorder: borde(AppColors.error, 2),
    );
  }
}
