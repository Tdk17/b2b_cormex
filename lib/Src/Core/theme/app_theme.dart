import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const navy = Color(0xFF0B1425);
  static const blue = Color(0xFF2563EB);
  static const gold = Color(0xFFD5A84C);
  static const canvas = Color(0xFFF4F6FA);
  static const ink = Color(0xFF182235);
  static const muted = Color(0xFF68758A);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: blue, primary: blue,
        surface: Colors.white, brightness: Brightness.light);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: ink, elevation: 0),
      cardTheme: CardThemeData(
        color: Colors.white, elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE7EBF2))),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFDCE2EC))),
      ),
    );
  }
}
