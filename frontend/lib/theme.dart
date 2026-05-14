import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color background = Color(0xFFFAF7F2); // Warm white
  static const Color surface = Color(0xFFF5EFE6); // Cream
  static const Color surfaceVariant = Color(0xFFE8DCCB); // Light beige glassmorphism
  static const Color accent1 = Color(0xFFC8A27A); // Bronze glow/accents
  static const Color accent2 = Color(0xFF8B5E3C); // Coffee brown highlights
  static const Color textPrimary = Color(0xFF5C3B28); // Dark brown text
  static const Color textSecondary = Color(0xFF8B5E3C); // Lighter brown text
  static const Color success = Color(0xFF2E7D32); // Refined operational green
  static const Color error = Color(0xFFD32F2F); // Refined operational red/amber
  static const Color warning = Color(0xFFF57C00); // Refined amber
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.accent2,
      colorScheme: const ColorScheme.light(
        primary: AppColors.accent2,
        secondary: AppColors.accent1,
        surface: AppColors.surface,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme).copyWith(
        displayLarge: GoogleFonts.sora(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textPrimary, letterSpacing: -0.5),
        displayMedium: GoogleFonts.sora(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary, letterSpacing: -0.5),
        titleLarge: GoogleFonts.sora(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        bodyLarge: GoogleFonts.inter(fontSize: 16, color: AppColors.textPrimary),
        bodyMedium: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary),
        labelLarge: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.accent2),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16), 
          side: const BorderSide(color: AppColors.surfaceVariant),
        ),
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent2,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
