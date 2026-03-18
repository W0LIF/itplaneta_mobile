import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'api_client.dart';

class ParserAPI {
  // Используем тот же baseUrl что и в ApiClient
  static String get baseUrl => ApiClient.baseUrl;

  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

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

  Future<Map<String, dynamic>> checkStatus() async {
    try {
      return await _request('/');
    } catch (e) {
      return {'status': 'error', 'message': e.toString()};
    }
  }

  Future<List<String>> getAvailableFiles() async {
    try {
      final data = await _request('/check-data');
      return List<String>.from(data['files'] ?? []);
    } catch (e) {
      print('Error getting files: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getCategories({String city = 'piter'}) async {
    try {
      final data = await _request('/categories?city=$city');
      return List<Map<String, dynamic>>.from(data['categories'] ?? []);
    } catch (e) {
      print('Error getting categories: $e');
      return [];
    }
  }

  Future<List<dynamic>> getDataFromFile(String filename, {String city = 'piter'}) async {
    try {
      return await _request('/data/$city/$filename');
    } catch (e) {
      print('Error getting data from $filename: $e');
      return [];
    }
  }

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

  Future<Map<String, dynamic>?> getDetail(String url) async {
    try {
      final encodedUrl = Uri.encodeComponent(url);
      return await _request('/detail?url=$encodedUrl');
    } catch (e) {
      print('Error getting detail: $e');
      return null;
    }
  }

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

final parserAPI = ParserAPI();