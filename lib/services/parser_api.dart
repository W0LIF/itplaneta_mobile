import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io';

class ParserAPI {
  // Базовый URL в зависимости от платформы
  static String get baseUrl {
    if (Platform.isAndroid) {
      // Для Android эмулятора
      return 'http://10.0.2.2:8001';
    } else if (Platform.isIOS) {
      // Для iOS эмулятора
      return 'http://127.0.0.1:8001';
    } else {
      // Для реальных устройств - нужно узнать IP компьютера
      // return 'http://192.168.1.100:8001';
      return 'http://localhost:8001';
    }
  }

  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Универсальный метод для запросов
  Future<dynamic> _request(String endpoint, {Map<String, String>? headers}) async {
    final url = Uri.parse('$baseUrl$endpoint');

    try {
      final response = await http.get(
        url,
        headers: {..._headers, ...?headers},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Request failed: $e');
      rethrow;
    }
  }

  // 1. Проверка статуса
  Future<Map<String, dynamic>> checkStatus() async {
    try {
      return await _request('/');
    } catch (e) {
      return {'status': 'error', 'message': e.toString()};
    }
  }

  // 2. Получить список файлов
  Future<List<String>> getAvailableFiles() async {
    try {
      final data = await _request('/check-data');
      return List<String>.from(data['files'] ?? []);
    } catch (e) {
      print('Error getting files: $e');
      return [];
    }
  }

  // 3. Получить категории
  Future<List<Map<String, dynamic>>> getCategories({String city = 'piter'}) async {
    try {
      final data = await _request('/categories?city=$city');
      return List<Map<String, dynamic>>.from(data['categories'] ?? []);
    } catch (e) {
      print('Error getting categories: $e');
      return [];
    }
  }

  // 4. Получить данные из файла
  Future<List<dynamic>> getDataFromFile(String filename, {String city = 'piter'}) async {
    try {
      return await _request('/data/$city/$filename');
    } catch (e) {
      print('Error getting data from $filename: $e');
      return [];
    }
  }

  // 5. Поиск
  Future<List<dynamic>> search(String query, {int limit = 50}) async {
    try {
      final encodedQuery = Uri.encodeComponent(query);
      final data = await _request('/search?query=$encodedQuery&limit=$limit');
      return data['results'] ?? [];
    } catch (e) {
      print('Search error: $e');
      return [];
    }
  }

  // 6. Детальная информация
  Future<Map<String, dynamic>?> getDetail(String url) async {
    try {
      final encodedUrl = Uri.encodeComponent(url);
      return await _request('/detail?url=$encodedUrl');
    } catch (e) {
      print('Error getting detail: $e');
      return null;
    }
  }

  // 7. Получить все данные
  Future<List<Map<String, dynamic>>> getAllData() async {
    try {
      final files = await getAvailableFiles();
      final List<Map<String, dynamic>> allData = [];

      for (var file in files) {
        final data = await getDataFromFile(file);
        allData.add({
          'source': file,
          'items': data,
        });
      }

      return allData;
    } catch (e) {
      print('Error getting all data: $e');
      return [];
    }
  }
}

// Создаем синглтон
final parserAPI = ParserAPI();