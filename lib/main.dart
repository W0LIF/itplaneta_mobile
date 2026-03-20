import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'router.dart';
import 'providers/theme_provider.dart';
import 'providers/auth_provider.dart';
import 'theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Создаем и инициализируем AuthProvider ДО запуска приложения
  final authProvider = AuthProvider();
  await authProvider.checkAuthStatus();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider.value(value: authProvider), // Сохраняем состояние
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
    final authProvider = Provider.of<AuthProvider>(context, listen: true); // listen: true для обновлений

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
      initialRoute: authProvider.isAuthenticated ? AppRouter.hub : AppRouter.login,
      onGenerateRoute: AppRouter.generateRoute,
      navigatorKey: NavigationService.navigatorKey,
    );
  }
}