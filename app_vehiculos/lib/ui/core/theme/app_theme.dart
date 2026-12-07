import 'package:flutter/material.dart';

class AppTheme {
  // Paleta Obsidian Charcoal + Crimson Red (inspirada en el diseño automotriz adjunto)
  static const Color bgPrimary = Color(0xFF0E0E10);
  static const Color bgSecondary = Color(0xFF141417);
  static const Color surfaceCard = Color(0xFF18181C);
  static const Color surfaceElevated = Color(0xFF212126);
  static const Color borderHairline = Color(0xFF2A2A30);
  static const Color borderMetallic = Color(0xFF474750);

  static const Color crimsonBright = Color(0xFFE11D24);
  static const Color crimsonPrimary = Color(0xFFC81018);
  static const Color crimsonMid = Color(0xFF7D060A);
  static const Color crimsonDark = Color(0xFF280305);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFD0D0D6);
  static const Color textMuted = Color(0xFF94949C);
  static const Color textSubtle = Color(0xFF66666E);

  static ThemeData dark() {
    const colorScheme = ColorScheme.dark(
      primary: crimsonBright,
      onPrimary: textPrimary,
      primaryContainer: crimsonDark,
      onPrimaryContainer: textPrimary,
      secondary: crimsonPrimary,
      onSecondary: textPrimary,
      surface: surfaceCard,
      onSurface: textPrimary,
      error: Color(0xFFFF5C5C),
      onError: bgPrimary,
      errorContainer: Color(0xFF3A1618),
      onErrorContainer: Color(0xFFFFB4B4),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bgPrimary,
      dividerColor: borderHairline,
      appBarTheme: const AppBarTheme(
        backgroundColor: bgPrimary,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surfaceCard,
        margin: EdgeInsets.zero,
        shape: BeveledRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: borderHairline, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceElevated,
        selectedColor: crimsonPrimary,
        side: const BorderSide(color: borderHairline),
        labelStyle: const TextStyle(color: textPrimary, fontSize: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF141418),
        labelStyle: const TextStyle(color: textMuted, fontSize: 13),
        hintStyle: const TextStyle(color: textSubtle, fontSize: 13),
        prefixIconColor: textMuted,
        suffixIconColor: textMuted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: borderHairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: borderHairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: crimsonBright, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: crimsonBright,
          foregroundColor: textPrimary,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            fontSize: 13,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: const BorderSide(color: borderMetallic, width: 1),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            fontSize: 12,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: const StadiumBorder(),
        ),
      ),
    );
  }

  static Color colorPorSegmento(String clave) {
    return switch (clave) {
      'compacto_urbano' => const Color(0xFF94A3B8),
      'sedan_ejecutivo' => crimsonBright,
      'suv_familiar' => const Color(0xFF38BDF8),
      'pickup_trabajo' => const Color(0xFFF59E0B),
      'electrico_deportivo' => const Color(0xFFFF3B42),
      _ => crimsonBright,
    };
  }

  static IconData iconoPorSegmento(String clave) {
    return switch (clave) {
      'compacto_urbano' => Icons.directions_car_filled_rounded,
      'sedan_ejecutivo' => Icons.airport_shuttle_outlined,
      'suv_familiar' => Icons.family_restroom_rounded,
      'pickup_trabajo' => Icons.local_shipping_rounded,
      'electrico_deportivo' => Icons.electric_bolt_rounded,
      _ => Icons.directions_car_rounded,
    };
  }
}
