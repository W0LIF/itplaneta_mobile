import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const String baseUrl = 'http://localhost:8001';
  //static const String baseUrl = 'http://10.0.2.2:8001'; Для Android эмулятора
  // Для iOS: 'http://localhost:8001'
  // Для реального устройства: 'http://192.168.1.100:8001'

  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  String? _token;

  // Установка токена после авторизации
  Future<void> setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Загрузка токена при старте
  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  // Очистка токена при выходе
  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // GET запрос
  Future<http.Response> get(String endpoint) async {
    await _ensureToken();
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers,
    );
    return _handleResponse(response);
  }

  // POST запрос
  Future<http.Response> post(String endpoint, {Map<String, dynamic>? body}) async {
    await _ensureToken();
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  // PUT запрос
  Future<http.Response> put(String endpoint, {Map<String, dynamic>? body}) async {
    await _ensureToken();
    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  // DELETE запрос
  Future<http.Response> delete(String endpoint) async {
    await _ensureToken();
    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers,
    );
    return _handleResponse(response);
  }

  // Multipart запрос для загрузки файлов
  Future<http.StreamedResponse> postMultipart(
      String endpoint, {
        required Map<String, String> fields,
        List<http.MultipartFile>? files,
      }) async {
    await _ensureToken();
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl$endpoint'));
    request.headers.addAll(await _headers);
    request.fields.addAll(fields);
    if (files != null) request.files.addAll(files);
    return await request.send();
  }

  // Заголовки с токеном
  Future<Map<String, String>> get _headers async {
    await _ensureToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  // Убедиться что токен загружен
  Future<void> _ensureToken() async {
    if (_token == null) {
      await loadToken();
    }
  }

  // Обработка ответа
  http.Response _handleResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        return response;
      case 401:
        throw Exception('Не авторизован');
      case 403:
        throw Exception('Доступ запрещен');
      case 404:
        throw Exception('Не найдено');
      default:
        throw Exception('Ошибка сервера: ${response.statusCode}');
    }
  }
}

final apiClient = ApiClient();