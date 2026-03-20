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
  String _currentCity = 'samara';

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  Map<String, int> get stats => _stats;
  List<Map<String, dynamic>> get queryHistory => _queryHistory;
  List<Achievement> get achievements => _achievements;
  String get currentCity => _currentCity;

  void setCity(String city) {
    _currentCity = city;
    notifyListeners();
    Storage.saveCurrentCity(city);
  }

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
      await _userService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _setError(e.toString());
      rethrow;
    }
  }

  Future<void> checkAuthStatus() async {
    _setLoading(true);
    try {
      print('🔍 Checking auth status...');

      // Сначала пробуем загрузить токен
      await _authService.loadToken();

      // Проверяем валидность токена через API
      final user = await _authService.validateToken();

      if (user != null) {
        _user = user;
        await loadUserData();
        print('✅ User is authenticated: ${user.email}');
      } else {
        _user = null;
        print('❌ User is not authenticated');
      }

      // Загружаем сохраненный город
      final savedCity = await Storage.getCurrentCity();
      if (savedCity != null) {
        _currentCity = savedCity;
      }
    } catch (e) {
      print('❌ Auth check failed: $e');
      _user = null;
    }
    _setLoading(false);
    notifyListeners();
  }

  Future<void> loadUserData() async {
    try {
      if (_user != null) {
        _stats = await _achievementService.getStats();
        _queryHistory = await _achievementService.getQueryHistory();
        _achievements = await _achievementService.getAchievements();
      }
      notifyListeners();
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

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

      print('✅ User registered: ${_user?.email}');

      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _authService.login(email, password);
      _user = User.fromJson(result['user']);
      await loadUserData();

      print('✅ User logged in: ${_user?.email}');

      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authService.logout();
    } catch (e) {
      print('Logout error: $e');
    } finally {
      await Storage.clearAll();
      _user = null;
      _stats = {};
      _queryHistory = [];
      _achievements = [];
      _currentCity = 'samara';
      _setLoading(false);
      notifyListeners();
      print('✅ User logged out');
    }
  }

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

  Future<Map<String, dynamic>?> sendBotQuery(String query) async {
    try {
      print('📤 Sending bot query: $query, city: $_currentCity');
      print('🔑 User authenticated: $isAuthenticated');

      final result = await _achievementService.sendBotQuery(query, _currentCity);

      print('✅ Bot response received');

      _stats['query_count'] = result['query_count'];

      _queryHistory.insert(0, {
        'query': query,
        'response': result['response'],
        'timestamp': DateTime.now(),
      });

      if (result['new_achievements'] != null) {
        _achievements.addAll(result['new_achievements']);
      }

      notifyListeners();
      return result;
    } catch (e) {
      print('❌ Error in sendBotQuery: $e');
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