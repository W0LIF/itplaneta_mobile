import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'router.dart';
import 'providers/theme_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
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
        scaffoldBackgroundColor: const Color(0xFFF5F5F7), // Светлый фон
        brightness: Brightness.light,
        colorScheme: ColorScheme.light(
          primary: const Color(0xFF8800DD),
          secondary: const Color(0xFF00F0FF),
          surface: Colors.white,
          background: const Color(0xFFF5F5F7),
        ),
      ),
      darkTheme: ThemeData(
        fontFamily: 'Inter',
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0C0C1C), // Темный фон
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFFAA00FF),
          secondary: const Color(0xFF00F0FF),
          surface: const Color(0xFF1A1A2E),
          background: const Color(0xFF0C0C1C),
        ),
      ),
      themeMode: themeProvider.themeMode,
      initialRoute: AppRouter.login,
      onGenerateRoute: AppRouter.generateRoute,
      navigatorKey: NavigationService.navigatorKey,
    );
  }
}