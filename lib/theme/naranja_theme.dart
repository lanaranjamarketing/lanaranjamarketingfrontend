import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NaranjaTheme {
  // Paleta oficial La Naranja Marketing
  static const Color primaryOrange = Color(0xFFF97316);
  static const Color amberGold = Color(0xFFF59E0B);
  static const Color lightAmber = Color(0xFFFBBF24);
  static const Color darkCharcoal = Color(0xFF1D1D1F);
  static const Color mutedSlate = Color(0xFF6E6E73);
  static const Color backgroundLight = Color(0xFFF5F5F7);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color softOrangeBg = Color(0xFFFFF7ED);

  static const LinearGradient orangeGradient = LinearGradient(
    colors: [primaryOrange, amberGold],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    final interTextTheme = GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: darkCharcoal,
      displayColor: darkCharcoal,
    );

    return base.copyWith(
      scaffoldBackgroundColor: backgroundLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryOrange,
        primary: primaryOrange,
        secondary: amberGold,
        surface: surfaceWhite,
        onSurface: darkCharcoal,
      ),
      textTheme: interTextTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceWhite,
        foregroundColor: darkCharcoal,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: darkCharcoal,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.black.withValues(alpha: 0.05)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: backgroundLight,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: amberGold, width: 1.5),
        ),
        labelStyle: const TextStyle(color: mutedSlate, fontSize: 13),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryOrange,
          foregroundColor: surfaceWhite,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
