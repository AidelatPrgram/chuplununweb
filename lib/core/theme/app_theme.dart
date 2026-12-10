import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppConstants.primary,
      surface: AppConstants.canvas,
    );
    final orangeScheme = scheme.copyWith(
      primary: AppConstants.primary,
      secondary: AppConstants.accent,
      surface: AppConstants.canvas,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: orangeScheme,
      scaffoldBackgroundColor: AppConstants.canvas,
      fontFamily: 'Aptos',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: AppConstants.ink,
          fontSize: 64,
          height: 1.02,
          fontWeight: FontWeight.w700,
          letterSpacing: -2.4,
        ),
        headlineMedium: TextStyle(
          color: AppConstants.ink,
          fontSize: 42,
          height: 1.1,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.3,
        ),
        titleLarge: TextStyle(
          color: AppConstants.ink,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(
          color: AppConstants.ink,
          fontSize: 16,
          height: 1.55,
        ),
        bodyMedium: TextStyle(
          color: AppConstants.mutedInk,
          fontSize: 14,
          height: 1.5,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppConstants.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppConstants.card,
        selectedColor: AppConstants.softOrange,
        side: const BorderSide(color: AppConstants.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppConstants.card,
        foregroundColor: AppConstants.ink,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppConstants.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppConstants.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppConstants.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppConstants.primary, width: 1.5),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppConstants.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppConstants.line),
        ),
      ),
    );
  }
}
