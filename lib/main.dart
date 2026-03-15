import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'router.dart';
import 'providers/theme_provider.dart';
import 'providers/auth_provider.dart';  // ✅ Добавляем AuthProvider
import 'theme/app_colors.dart';

void main() {
  runApp(
    MultiProvider(  // Меняем на MultiProvider для нескольких провайдеров
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()), // ✅ Добавляем AuthProvider
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'City Assistant',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Inter',
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.lightBackground,
        brightness: Brightness.light,
        colorScheme: ColorScheme.light(
          primary: AppColors.lightAccentPurple,
          secondary: AppColors.lightAccentCyan,
          surface: AppColors.lightSurface,
          background: AppColors.lightBackground,
          onPrimary: Colors.white,
          onSurface: AppColors.lightTextPrimary,
          onBackground: AppColors.lightTextPrimary,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColors.lightTextPrimary),
          titleTextStyle: TextStyle(
            color: AppColors.lightTextPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Inter',
          ),
        ),
        dividerTheme: DividerThemeData(
          color: AppColors.lightTextSecondary.withOpacity(0.1),
        ),
        cardTheme: CardThemeData(
          color: AppColors.lightSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.black.withOpacity(0.05)),
          ),
        ),
      ),
      darkTheme: ThemeData(
        fontFamily: 'Inter',
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.cosmicBlack,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: AppColors.vibrantPurple,
          secondary: AppColors.electricCyan,
          surface: AppColors.darkBlue,
          background: AppColors.cosmicBlack,
        ),
      ),
      themeMode: themeProvider.themeMode,
      initialRoute: AppRouter.login,
      onGenerateRoute: AppRouter.generateRoute,
      navigatorKey: NavigationService.navigatorKey,
    );
  }
}