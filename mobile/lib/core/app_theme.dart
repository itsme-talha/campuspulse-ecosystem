import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color mistLight = Color(0xFFB8D8D8);
  static const Color surfaceCanvas = Color(0xFFEEF5F5);
  static const Color cardSurface = Color(0xFFF7FBFB);
  static const Color sageTeal = Color(0xFF7A9E9F);
  static const Color deepSlate = Color(0xFF4F6367);
  static const Color darkSlate = Color(0xFF263235);
  static const Color danger = Color(0xFFC94A4A);
  static const Color success = Color(0xFF2E7D63);
  static const Color warning = Color(0xFFD98A2B);
}

class AppTheme {
  static ThemeData get theme {
    final baseText = GoogleFonts.plusJakartaSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.surfaceCanvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.sageTeal,
        primary: AppColors.sageTeal,
        secondary: AppColors.deepSlate,
        surface: AppColors.cardSurface,
      ),
      textTheme: baseText.apply(
        bodyColor: AppColors.darkSlate,
        displayColor: AppColors.darkSlate,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.deepSlate),
        titleTextStyle: TextStyle(
          color: AppColors.darkSlate,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
