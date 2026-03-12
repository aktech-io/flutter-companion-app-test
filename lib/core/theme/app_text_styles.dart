import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // Display font (Sora) - headings
  static const _displayFamily = 'Sora';
  // Body font (Inter) - body text
  static const _bodyFamily = 'Inter';
  // Mono font (JetBrains Mono) - code
  static const _monoFamily = 'JetBrains Mono';

  static const displayLarge = TextStyle(
    fontFamily: _displayFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 2.25 / 1.75,
    color: AppColors.foreground,
  );

  static const displayMedium = TextStyle(
    fontFamily: _displayFamily,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 2.0 / 1.625,
    color: AppColors.foreground,
  );

  static const displaySmall = TextStyle(
    fontFamily: _displayFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.75 / 1.25,
    color: AppColors.foreground,
  );

  static const headlineMedium = TextStyle(
    fontFamily: _displayFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.5 / 0.9375,
    color: AppColors.foreground,
  );

  static const bodyLarge = TextStyle(
    fontFamily: _bodyFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5 / 0.875,
    color: AppColors.cardForeground,
  );

  static const bodyMedium = TextStyle(
    fontFamily: _bodyFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.25 / 0.8125,
    color: AppColors.cardForeground,
  );

  static const bodySmall = TextStyle(
    fontFamily: _bodyFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.0 / 0.75,
    color: AppColors.mutedForeground,
  );

  static const labelLarge = TextStyle(
    fontFamily: _bodyFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.foreground,
  );

  static const labelSmall = TextStyle(
    fontFamily: _bodyFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.mutedForeground,
  );

  static const mono = TextStyle(
    fontFamily: _monoFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.cardForeground,
  );
}
