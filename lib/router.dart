import 'package:flutter/material.dart';
import 'screens/notifications_screen.dart';
import 'screens/onboarding.dart';
import 'screens/main_hub.dart';
import 'screens/chat.dart';
import 'screens/task_tracker.dart';
import 'screens/city_map.dart';
import 'screens/profile.dart';
import 'screens/login_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/register_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/demo_screen.dart';
import 'screens/entertainment_screen.dart';
import 'screens/work_screen.dart';
import 'screens/task_detail_screen.dart';
import 'models/task.dart'; // ← ДОБАВЬТЕ ЭТОТ ИМПОРТ!

class AppRouter {
  // Названия маршрутов
  static const String login = '/';
  static const String loginAlt = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String demo = '/demo';
  static const String onboarding = '/onboarding';
  static const String hub = '/hub';
  static const String chat = '/chat';
  static const String tasks = '/tasks';
  static const String map = '/map';
  static const String profile = '/profile';
  static const String notifications = '/notifications';
  static const String entertainment = '/entertainment';
  static const String work = '/work';
  static const String settings = '/settings';
  static const String taskDetail = '/task-detail';

  // Метод для генерации маршрутов
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRouter.login:
      case AppRouter.loginAlt:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case AppRouter.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());

      case AppRouter.forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());

      case AppRouter.demo:
        return MaterialPageRoute(builder: (_) => const DemoScreen());

      case AppRouter.onboarding:
        return MaterialPageRoute(builder: (_) => const Onboarding());

      case AppRouter.hub:
        return MaterialPageRoute(builder: (_) => const MainHub());

      case AppRouter.chat:
        return MaterialPageRoute(builder: (_) => const Chat());

      case AppRouter.tasks:
        return MaterialPageRoute(builder: (_) => const TaskTracker());

      case AppRouter.map:
        return MaterialPageRoute(builder: (_) => const CityMap());

      case AppRouter.profile:
        return MaterialPageRoute(builder: (_) => const Profile());

      case AppRouter.notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());

      case AppRouter.entertainment:
        return MaterialPageRoute(builder: (_) => const EntertainmentScreen());

      case AppRouter.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());

      case AppRouter.work:
        return MaterialPageRoute(
          builder: (_) => const WorkScreen(),
        );

      case AppRouter.taskDetail:
        final task = settings.arguments as Task; // ← ТЕПЕРЬ Task импортирован!
        return MaterialPageRoute(
          builder: (_) => TaskDetailScreen(task: task),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            backgroundColor: const Color(0xFF0C0C1C),
            body: Center(
              child: Text(
                '404 - Страница не найдена: ${settings.name}',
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