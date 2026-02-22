import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  static const double radius = 10.0; // --radius: 0.625rem

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      // Цвета
      primaryColor: AppColors.electricCyan,
      scaffoldBackgroundColor: AppColors.cosmicBlack,

      // Цветовые схемы
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.electricCyan,
        onPrimary: AppColors.cosmicBlack,
        secondary: AppColors.vibrantPurple,
        onSecondary: AppColors.white,
        error: AppColors.electricPink,
        onError: AppColors.white,
        surface: AppColors.darkBlue,
        onSurface: AppColors.white,
        surfaceTint: AppColors.darkBlue,
        tertiary: AppColors.emerald,
        onTertiary: AppColors.cosmicBlack,
        outline: AppColors.borderWhite10,
        outlineVariant: AppColors.microText,
        shadow: AppColors.black25,
        scrim: AppColors.cosmicBlack,
        inverseSurface: AppColors.darkBlue,
        onInverseSurface: AppColors.white,
        inversePrimary: AppColors.electricCyan,
        surfaceContainerHighest: AppColors.darkBlue,
      ),

      // Текстовые темы
      textTheme: const TextTheme(
        displayLarge: AppTextStyles.h1,
        displayMedium: AppTextStyles.h2,
        displaySmall: AppTextStyles.h3,
        headlineLarge: AppTextStyles.h1,
        headlineMedium: AppTextStyles.h2,
        headlineSmall: AppTextStyles.h3,
        titleLarge: AppTextStyles.h2,
        titleMedium: AppTextStyles.h3,
        titleSmall: AppTextStyles.h4,
        bodyLarge: AppTextStyles.body,
        bodyMedium: AppTextStyles.input,
        bodySmall: AppTextStyles.caption,
        labelLarge: AppTextStyles.button,
        labelMedium: AppTextStyles.label,
        labelSmall: AppTextStyles.overline,
      ),

      // Стили для AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: AppTextStyles.h2,
        iconTheme: IconThemeData(color: AppColors.white),
      ),

      // Стили для карточек - ИСПРАВЛЕНО: CardThemeData вместо CardTheme
      cardTheme: CardThemeData(
        color: AppColors.darkBlue70,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: AppColors.borderWhite10,
            width: 0.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
      ),

      // Стили для кнопок
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.electricCyan,
          foregroundColor: AppColors.cosmicBlack,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
          textStyle: AppTextStyles.button.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.cosmicBlack,
          ),
          elevation: 0,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.white, width: 2),
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
          textStyle: AppTextStyles.button,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.electricCyan,
          textStyle: AppTextStyles.button,
        ),
      ),

      // Стили для input
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkBlue70,
        hintStyle: TextStyle(color: AppColors.microText),
        labelStyle: TextStyle(color: AppColors.microText),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide(color: AppColors.electricCyan, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide(color: AppColors.electricPink, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide(color: AppColors.electricPink, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      ),

      // Стили для Divider
      dividerTheme: DividerThemeData(
        color: AppColors.borderWhite10,
        thickness: 1,
        space: 1,
      ),

      // Стили для BottomNavigationBar
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.darkBlue70,
        selectedItemColor: AppColors.electricCyan,
        unselectedItemColor: AppColors.microText,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: AppTextStyles.caption,
        unselectedLabelStyle: AppTextStyles.caption,
      ),

      // Стили для Switch
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.electricCyan;
          }
          return AppColors.lightGray;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.electricCyan30;
          }
          return AppColors.white20;
        }),
      ),

      // Стили для Slider
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.electricCyan,
        inactiveTrackColor: AppColors.white20,
        thumbColor: AppColors.electricCyan,
        overlayColor: AppColors.electricCyan.withOpacity(0.1),
        valueIndicatorColor: AppColors.electricCyan,
        valueIndicatorTextStyle: const TextStyle(color: AppColors.cosmicBlack),
      ),

      // Стили для Progress Indicator
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.electricCyan,
        circularTrackColor: AppColors.white20,
        linearTrackColor: AppColors.white20,
      ),

      // Стили для Dialog - ИСПРАВЛЕНО: DialogThemeData вместо DialogTheme
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.darkBlue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: AppColors.borderWhite10),
        ),
        titleTextStyle: AppTextStyles.h2,
        contentTextStyle: AppTextStyles.input,
      ),

      // Стили для BottomSheet
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.darkBlue,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        elevation: 0,
        modalBackgroundColor: AppColors.darkBlue,
      ),

      // Стили для Snackbar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkBlue,
        contentTextStyle: AppTextStyles.input.copyWith(color: AppColors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.borderWhite10),
        ),
        elevation: 0,
      ),

      // Стили для Tooltip
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.darkBlue,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.borderWhite10),
        ),
        textStyle: AppTextStyles.caption,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),

      // Стили для Chip
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkBlue50,
        disabledColor: AppColors.darkBlue.withOpacity(0.3),
        selectedColor: AppColors.electricCyan,
        secondarySelectedColor: AppColors.vibrantPurple,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        labelStyle: AppTextStyles.caption,
        secondaryLabelStyle: AppTextStyles.caption,
        brightness: Brightness.dark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.borderWhite10, width: 0.5),
        ),
      ),

      // Стили для PopupMenu
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.darkBlue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.borderWhite10),
        ),
        textStyle: AppTextStyles.input,
        elevation: 0,
      ),

      // Стили для TabBar - ИСПРАВЛЕНО: TabBarThemeData вместо TabBarTheme
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.electricCyan,
        unselectedLabelColor: AppColors.microText,
        labelStyle: AppTextStyles.button,
        unselectedLabelStyle: AppTextStyles.button,
        indicatorColor: AppColors.electricCyan,
      ),

      // Стили для Checkbox
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.electricCyan;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(AppColors.cosmicBlack),
        side: const BorderSide(color: AppColors.microText, width: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),

      // Стили для Radio
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.electricCyan;
          }
          return AppColors.microText;
        }),
      ),

      // Стили для FloatingActionButton
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.electricCyan,
        foregroundColor: AppColors.cosmicBlack,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        disabledElevation: 0,
        shape: const CircleBorder(),
      ),
    );
  }

  static ThemeData get darkTheme {
    return lightTheme;
  }

  // Градиенты
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [AppColors.electricCyan, AppColors.vibrantPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [AppColors.electricCyan, AppColors.electricCyan],
  );

  static const LinearGradient dangerGradient = LinearGradient(
    colors: [AppColors.electricPink, AppColors.electricPink],
  );

  static LinearGradient get darkGradient => const LinearGradient(
    colors: [AppColors.darkBlue, AppColors.darkBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// Расширение для контекста
extension AppThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  AppColors get colors => AppColors();
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
}