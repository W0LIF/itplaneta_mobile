import 'package:flutter/material.dart';

class AppColors {
  // Основная палитра
  static const Color cosmicBlack = Color(0xFF0C0C1C);
  static const Color darkBlue = Color(0xFF1A1A2E);
  static const Color electricCyan = Color(0xFF00F0FF);
  static const Color vibrantPurple = Color(0xFFAA00FF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGray = Color(0xFFB0B0C0);
  static const Color microText = Color(0xFF8A8A9E);
  static const Color emerald = Color(0xFF00E676);
  static const Color electricPink = Color(0xFFFF1A6B);

  // Светлая палитра (Apple-style / Modern Clean)
  static const Color lightBackground = Color(0xFFF2F2F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF1C1C1E);
  static const Color lightTextSecondary = Color(0xFF8E8E93);
  static const Color lightAccentPurple = Color(0xFF8800DD);
  static const Color lightAccentCyan = Color(0xFF0088DD);

  // Полупрозрачные варианты
  static Color get borderWhite10 => white.withOpacity(0.1);
  static Color get darkBlue70 => darkBlue.withOpacity(0.7);
  static Color get darkBlue50 => darkBlue.withOpacity(0.5);
  static Color get electricCyan30 => electricCyan.withOpacity(0.3);
  static Color get vibrantPurple30 => vibrantPurple.withOpacity(0.3);
  static Color get white20 => white.withOpacity(0.2);
  static Color get white10 => white.withOpacity(0.1);
  static Color get black25 => Colors.black.withOpacity(0.25);
}

// Расширение для удобного доступа к цветам в теме
extension AppThemeColors on ThemeData {
  AppColors get colors => AppColors();
}