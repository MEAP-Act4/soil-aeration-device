import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF558B2F); // soil green
  static const Color soil = Color(0xFF6D4C41);
  static const Color running = Color(0xFF2E7D32);
  static const Color idle = Color(0xFF90A4AE);

  static ThemeData get light {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: primary, primary: primary),
      useMaterial3: true,
    );
    return base.copyWith(
      scaffoldBackgroundColor: const Color(0xFFF4F7F0),
      appBarTheme: const AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
