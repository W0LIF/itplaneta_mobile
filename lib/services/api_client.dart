import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  // 🌐 ОНЛАЙН СЕРВЕР
  static const String baseUrl = 'https://backendsql-production.up.railway.app';

  // Локальные адреса (закомментированы)
  // static const String baseUrl = 'http://localhost:8001'; // для Chrome
  // static const String baseUrl = 'http://10.0.2.2:8001'; // для Android эмулятора

  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  String? _token;

  // ✅ Добавляем публичный геттер для headers
  Future<Map<String, String>> get headers async {
    await _ensureToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Future<void> setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Future<http.Response> get(String endpoint) async {
    await _ensureToken();
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: await headers,  // используем геттер
    ).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  Future<http.Response> post(String endpoint, {Map<String, dynamic>? body}) async {
    await _ensureToken();
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: await headers,  // используем геттер
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  Future<http.Response> put(String endpoint, {Map<String, dynamic>? body}) async {
    await _ensureToken();
    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: await headers,  // используем геттер
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  Future<http.Response> delete(String endpoint) async {
    await _ensureToken();
    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: await headers,  // используем геттер
    ).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  Future<void> _ensureToken() async {
    if (_token == null) {
      await loadToken();
    }
  }

  http.Response _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }
    throw Exception('HTTP Error: ${response.statusCode}');
  }
}

final apiClient = ApiClient();