import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../services/achievement_service.dart';
import '../models/user.dart';
import '../utils/storage.dart';
import '../models/achievement.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  final AchievementService _achievementService = AchievementService();

  User? _user;
  bool _isLoading = false;
  String? _error;
  Map<String, int> _stats = {};
  List<Map<String, dynamic>> _queryHistory = [];
  List<Achievement> _achievements = [];

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  Map<String, int> get stats => _stats;
  List<Map<String, dynamic>> get queryHistory => _queryHistory;
  List<Achievement> get achievements => _achievements;
  void clearError() {
    _error = null;
    notifyListeners();
  }
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // Вызываем сервис для смены пароля
      await _userService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _setError(e.toString());
      rethrow; // Пробрасываем ошибку дальше для обработки в UI
    }
  }
  Future<void> checkAuthStatus() async {
    _setLoading(true);
    try {
      _user = await _authService.validateToken();
      if (_user != null) {
        await loadUserData();
      }
    } catch (e) {
      print('Auth check failed: $e');
    }
    _setLoading(false);
  }

  // ЗАГРУЗКА ВСЕХ ДАННЫХ ПОЛЬЗОВАТЕЛЯ
  Future<void> loadUserData() async {
    try {
      // Загружаем профиль
      _user = await _userService.fetchUserData();

      // Загружаем статистику
      _stats = await _achievementService.getStats();

      // Загружаем историю
      _queryHistory = await _achievementService.getQueryHistory();

      // Загружаем достижения
      _achievements = await _achievementService.getAchievements();

      notifyListeners();
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  // РЕГИСТРАЦИЯ
  Future<bool> register({
    required String email,
    required String password,
    String? name,
    String? phone,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _authService.register(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );

      _user = User.fromJson(result['user']);
      await loadUserData();

      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // ВХОД
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _authService.login(email, password);
      _user = User.fromJson(result['user']);
      await loadUserData();

      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // ВЫХОД
  Future<void> logout() async {
    _setLoading(true);
    await _authService.logout();
    await Storage.clearAll();
    _user = null;
    _stats = {};
    _queryHistory = [];
    _achievements = [];
    _setLoading(false);
    notifyListeners();
  }

  // ОБНОВЛЕНИЕ ПРОФИЛЯ
  Future<bool> updateProfile({
    String? name,
    String? phone,
  }) async {
    try {
      _user = await _userService.updateProfile(
        name: name,
        phone: phone,
      );
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // ОТПРАВКА ЗАПРОСА К БОТУ
  Future<Map<String, dynamic>?> sendBotQuery(String query) async {
    try {
      final result = await _achievementService.sendBotQuery(query);

      // Обновляем статистику
      _stats['query_count'] = result['query_count'];

      // Добавляем в историю
      _queryHistory.insert(0, {
        'query': query,
        'response': result['response'],
        'timestamp': DateTime.now(),
      });

      // Добавляем новые достижения
      if (result['new_achievements'] != null) {
        _achievements.addAll(result['new_achievements']);
      }

      notifyListeners();
      return result;
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}