import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // Display font (Montserrat) - headings
  static String get _displayFamily => GoogleFonts.montserrat().fontFamily!;
  // Body font (DM Sans) - body text
  static String get _bodyFamily => GoogleFonts.dmSans().fontFamily!;
  // Mono font (JetBrains Mono) - codes/IDs
  static String get _monoFamily => GoogleFonts.jetBrainsMono().fontFamily!;

  static TextStyle get displayLarge => TextStyle(
    fontFamily: _displayFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 2.25 / 1.75,
    color: AppColors.foreground,
  );

  static TextStyle get displayMedium => TextStyle(
    fontFamily: _displayFamily,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 2.0 / 1.625,
    color: AppColors.foreground,
  );

  static TextStyle get displaySmall => TextStyle(
    fontFamily: _displayFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.75 / 1.25,
    color: AppColors.foreground,
  );

  static TextStyle get headlineMedium => TextStyle(
    fontFamily: _displayFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.5 / 0.9375,
    color: AppColors.foreground,
  );

  static TextStyle get bodyLarge => TextStyle(
    fontFamily: _bodyFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5 / 0.875,
    color: AppColors.cardForeground,
  );

  static TextStyle get bodyMedium => TextStyle(
    fontFamily: _bodyFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.25 / 0.8125,
    color: AppColors.cardForeground,
  );

  static TextStyle get bodySmall => TextStyle(
    fontFamily: _bodyFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.0 / 0.75,
    color: AppColors.mutedForeground,
  );

  static TextStyle get labelLarge => TextStyle(
    fontFamily: _bodyFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.foreground,
  );

  static TextStyle get labelSmall => TextStyle(
    fontFamily: _bodyFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.mutedForeground,
  );

  static TextStyle get mono => TextStyle(
    fontFamily: _monoFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.cardForeground,
  );
}
