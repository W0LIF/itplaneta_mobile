import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const String baseUrl = 'https://backendsql-production.up.railway.app';

  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  String? _token;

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
    print('✅ Token saved: ${token.substring(0, min(20, token.length))}...');
  }

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    if (_token != null) {
      print('✅ Token loaded: ${_token!.substring(0, min(20, _token!.length))}...');
    } else {
      print('⚠️ No token found in storage');
    }
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    print('✅ Token cleared');
  }

  Future<http.Response> get(String endpoint) async {
    await _ensureToken();
    print('📡 GET request to: $baseUrl$endpoint');
    print('🔑 Token present: ${_token != null}');

    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: await headers,
    ).timeout(const Duration(seconds: 10));

    print('📥 GET response status: ${response.statusCode}');
    return _handleResponse(response);
  }

  Future<http.Response> post(String endpoint, {Map<String, dynamic>? body}) async {
    await _ensureToken();

    print('📡 POST request to: $baseUrl$endpoint');
    print('🔑 Token present: ${_token != null}');
    print('📦 Body: $body');

    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: await headers,
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 10));

    print('📥 POST response status: ${response.statusCode}');
    if (response.statusCode != 200) {
      print('📥 POST response body: ${response.body}');
    }

    return _handleResponse(response);
  }

  Future<http.Response> put(String endpoint, {Map<String, dynamic>? body}) async {
    await _ensureToken();
    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: await headers,
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  Future<http.Response> delete(String endpoint) async {
    await _ensureToken();
    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: await headers,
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

    // Если получили 401, значит токен недействителен
    if (response.statusCode == 401) {
      print('⚠️ Token expired or invalid, clearing...');
      clearToken();
      throw Exception('Session expired. Please login again.');
    }

    print('❌ HTTP Error: ${response.statusCode}, body: ${response.body}');
    throw Exception('HTTP Error: ${response.statusCode}');
  }
}

final apiClient = ApiClient();