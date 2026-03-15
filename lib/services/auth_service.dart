import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_client.dart';
import '../models/user.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();

  // 1. РЕГИСТРАЦИЯ
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    String? name,
    String? phone,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiClient.baseUrl}/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'name': name,
          'phone': phone,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        await _apiClient.setToken(data['token']);
        return data;
      } else {
        throw Exception('Ошибка регистрации: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Ошибка сети: $e');
    }
  }

  // 2. АВТОРИЗАЦИЯ (ВХОД)
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiClient.baseUrl}/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _apiClient.setToken(data['token']);
        return data;
      } else {
        throw Exception('Неверный email или пароль');
      }
    } catch (e) {
      throw Exception('Ошибка сети: $e');
    }
  }

  // 3. ЗАБЫЛ ПАРОЛЬ - ЗАПРОС КОДА
  Future<void> forgotPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiClient.baseUrl}/auth/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );

      if (response.statusCode != 200) {
        throw Exception('Ошибка отправки кода');
      }
    } catch (e) {
      throw Exception('Ошибка сети: $e');
    }
  }

  // 4. СБРОС ПАРОЛЯ (ПОДТВЕРЖДЕНИЕ КОДА)
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiClient.baseUrl}/auth/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'code': code,
          'new_password': newPassword,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Неверный код или ошибка сброса');
      }
    } catch (e) {
      throw Exception('Ошибка сети: $e');
    }
  }

  // 5. ВЫХОД
  Future<void> logout() async {
    try {
      await _apiClient.post('/auth/logout');
    } catch (e) {
      print('Logout error: $e');
    } finally {
      await _apiClient.clearToken();
    }
  }

  // 6. ПРОВЕРКА ТОКЕНА ПРИ ЗАПУСКЕ
  Future<User?> validateToken() async {
    try {
      await _apiClient.loadToken();
      final response = await _apiClient.get('/auth/validate');
      final data = jsonDecode(response.body);
      return User.fromJson(data['user']);
    } catch (e) {
      return null;
    }
  }
}

final authService = AuthService();