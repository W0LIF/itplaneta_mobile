import 'package:flutter/material.dart';
import 'screens/onboarding.dart';
import 'screens/main_hub.dart';
import 'screens/chat.dart';
import 'screens/task_tracker.dart';
import 'screens/city_map.dart';

class AppRouter {
  // Названия маршрутов
  static const String onboarding = '/';
  static const String hub = '/hub';
  static const String chat = '/chat';
  static const String tasks = '/tasks';
  static const String map = '/map';

  // Метод для генерации маршрутов
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case onboarding:
        return MaterialPageRoute(builder: (_) => const Onboarding());
      case hub:
        return MaterialPageRoute(builder: (_) => const MainHub());
      case chat:
        return MaterialPageRoute(builder: (_) => const Chat());
      case tasks:
        return MaterialPageRoute(builder: (_) => const TaskTracker());
      case map:
        return MaterialPageRoute(builder: (_) => const CityMap());
      default:
      // Если маршрут не найден - показываем 404
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            backgroundColor: const Color(0xFF0C0C1C),
            body: Center(
              child: Text(
                '404 - Страница не найдена',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        );
    }
  }
}

// Класс для навигации (удобные методы для перехода)
class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static void navigateTo(String routeName, {Object? arguments}) {
    navigatorKey.currentState?.pushNamed(routeName, arguments: arguments);
  }

  static void navigateReplaceTo(String routeName, {Object? arguments}) {
    navigatorKey.currentState?.pushReplacementNamed(routeName, arguments: arguments);
  }

  static void goBack() {
    navigatorKey.currentState?.pop();
  }
}