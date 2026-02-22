import 'package:flutter/material.dart';
import 'app_colors.dart'; // Добавьте импорт цветов

class AppTextStyles {
  // Базовые веса
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight normal = FontWeight.w400;
  static const FontWeight bold = FontWeight.w700;

  // Размеры
  static const double fontSizeBase = 16.0;
  static const double textXs = 12.0;
  static const double textSm = 14.0;
  static const double textBase = 16.0;
  static const double textLg = 18.0;
  static const double textXl = 20.0;
  static const double text2xl = 24.0;
  static const double text3xl = 30.0;
  static const double text4xl = 36.0;

  // Стили для разных элементов с явным указанием цвета
  static const TextStyle h1 = TextStyle(
    fontSize: text2xl,
    fontWeight: medium,
    height: 1.5,
    color: AppColors.white, // Добавлен цвет
  );

  static const TextStyle h2 = TextStyle(
    fontSize: textXl,
    fontWeight: medium,
    height: 1.5,
    color: AppColors.white,
  );

  static const TextStyle h3 = TextStyle(
    fontSize: textLg,
    fontWeight: medium,
    height: 1.5,
    color: AppColors.white,
  );

  static const TextStyle h4 = TextStyle(
    fontSize: textBase,
    fontWeight: medium,
    height: 1.5,
    color: AppColors.white,
  );

  static const TextStyle label = TextStyle(
    fontSize: textBase,
    fontWeight: medium,
    height: 1.5,
    color: AppColors.white,
  );

  static const TextStyle button = TextStyle(
    fontSize: textBase,
    fontWeight: medium,
    height: 1.5,
    color: AppColors.white,
    letterSpacing: 0.5, // Добавлено для кнопок
  );

  static const TextStyle input = TextStyle(
    fontSize: textBase,
    fontWeight: normal,
    height: 1.5,
    color: AppColors.white,
  );

  static const TextStyle caption = TextStyle(
    fontSize: textSm,
    fontWeight: normal,
    height: 1.5,
    color: AppColors.microText, // Серый цвет для caption
  );

  static const TextStyle overline = TextStyle(
    fontSize: textXs,
    fontWeight: normal,
    height: 1.5,
    color: AppColors.microText,
    letterSpacing: 1.0, // Добавлено для overline
  );

  // Дополнительные стили
  static const TextStyle body = TextStyle(
    fontSize: textBase,
    fontWeight: normal,
    height: 1.5,
    color: AppColors.white,
  );
}