import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ChipiColors {
  static const Color pinkPrimary = Color(0xFFFF7EB6);
  static const Color pinkSoft = Color(0xFFFFE3EE);
  static const Color peach = Color(0xFFFFB88C);
  static const Color peachSoft = Color(0xFFFFECE0);
  static const Color cream = Color(0xFFFFFAF2);
  static const Color butterYellow = Color(0xFFFFE58F);
  static const Color lavender = Color(0xFFD8C7FF);
  static const Color lavenderSoft = Color(0xFFF2EDFF);
  static const Color chocoText = Color(0xFF3E2723);
  static const Color mutedText = Color(0xFF75605A);
  static const Color mintSuccess = Color(0xFF2E7D5B);
  static const Color coralDanger = Color(0xFFD9485F);
}

String formatRupiah(num amount) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return formatter.format(amount);
}

ThemeData buildChipiTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: ChipiColors.pinkPrimary,
    brightness: Brightness.light,
    primary: ChipiColors.pinkPrimary,
    onPrimary: Colors.white,
    secondary: ChipiColors.peach,
    onSecondary: ChipiColors.chocoText,
    tertiary: ChipiColors.lavender,
    surface: ChipiColors.cream,
    onSurface: ChipiColors.chocoText,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: ChipiColors.cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: ChipiColors.cream,
      foregroundColor: ChipiColors.chocoText,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: ChipiColors.chocoText,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: ChipiColors.pinkSoft, width: 1.2),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: ChipiColors.pinkSoft),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: ChipiColors.pinkSoft),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: ChipiColors.pinkPrimary,
          width: 1.8,
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ChipiColors.pinkPrimary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
