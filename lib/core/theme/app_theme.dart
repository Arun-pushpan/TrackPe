import 'package:flutter/material.dart';

class AppTheme {
  // Brand Colors (Premium Dark Theme)
  static const Color background = Color(0xFF0F0F12);
  static const Color background2 = Color(0xff191919);
  static const Color surface = Color(0xFF18181C); // Card Surface Dark Gray
  static const Color surfaceLight = Color(0xFF232329);
  static const Color bottomSheet = Color(0xFF1F1F1F); // Accent Surface
  static const Color bottomSheetBoarder = Color(0xFF454545);
  static const Color bottomSheetCategoryBoarder = Color(0xFF2A2A2A);

  static const Color primary = Color(0xFF312ECB);
  static const Color primary2 = Color(0xFF007AFF);

  static const Color primaryLight = Color(0xFF4A65E6);
  static const Color primaryDark = Color(0xFF1B2EA6);
  static const Color primaryDark2 = Color(0xFF312ECB);
  static const Color credit = Color(0xFF0F8300); // Emerald Green for Income
  static const Color credit2 = Color(0xFF34FF4C);
  static const Color credit3 = Color(0xFF147721);
  static const Color credit4 = Color(0xFF031C00);
  static const Color credit5 = Color(0xFF1DC533);
  static const Color credit6 = Color(0xFF008500);
  static const Color debit = Color(0xFFB50303); // Ruby Red for Expense
  static const Color debit2 = Color(0xFF250000);
  static const Color debit3 = Color(0xFFFF3437);

  static const Color textPrimary = Color(0xFFF3F4F6); // Off-white
  static const Color textSecondary = Color(0xFFBFBFBF); // Cool Gray
  static const Color textMuted = Color(0xFF6B7280); // Dimmed Gray

  static const Color border = Color(0xFF2C2C35); // Subtle border line

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primary,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: primaryLight,
        background: background,
        surface: surface,
        onPrimary: Colors.white,
        onBackground: textPrimary,
        onSurface: textPrimary,
        error: debit,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: border, width: 0.5),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: debit, width: 1),
        ),
        labelStyle: const TextStyle(color: textSecondary),
        hintStyle: const TextStyle(color: textMuted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: textPrimary,
          fontSize: 28,
          fontWeight: FontWeight.bold,
          letterSpacing: -1,
        ),
        headlineMedium: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        titleMedium: TextStyle(
          color: textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: TextStyle(color: textPrimary, fontSize: 16),
        bodyMedium: TextStyle(color: textSecondary, fontSize: 14),
        labelLarge: TextStyle(
          color: textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
