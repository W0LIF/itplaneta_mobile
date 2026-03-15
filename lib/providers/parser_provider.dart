import 'package:flutter/material.dart';
import '../services/parser_api.dart';
import '../models/parser_models.dart';

class ParserProvider extends ChangeNotifier {
  List<Category> _categories = [];
  List<ParserItem> _items = [];
  List<ParserItem> _searchResults = [];
  bool _isLoading = false;
  String? _error;
  bool _isServerAvailable = false;

  List<Category> get categories => _categories;
  List<ParserItem> get items => _items;
  List<ParserItem> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isServerAvailable => _isServerAvailable;

  Future<void> init() async {
    _setLoading(true);
    try {
      final status = await parserAPI.checkStatus();
      _isServerAvailable = status['status'] != 'error';

      if (_isServerAvailable) {
        await loadCategories();
      }
    } catch (e) {
      _isServerAvailable = false;
      _setError('Сервер недоступен. Убедитесь, что бэкенд запущен.');
    }
    _setLoading(false);
  }

  Future<void> loadCategories() async {
    if (!_isServerAvailable) return;

    _setLoading(true);
    try {
      final categoriesData = await parserAPI.getCategories();
      _categories = categoriesData
          .map((json) => Category.fromJson(json))
          .toList();
      if (_categories.isNotEmpty) {
        await loadCategoryData(_categories.first.file);
      }
    } catch (e) {
      _setError('Ошибка загрузки категорий: $e');
    }
    _setLoading(false);
  }
  Future<void> loadCategoryData(String filename) async {
    if (!_isServerAvailable) return;

    _setLoading(true);
    try {
      final data = await parserAPI.getDataFromFile(filename);
      _items = data.map((json) => ParserItem.fromJson(json)).toList();
    } catch (e) {
      _setError('Ошибка загрузки данных: $e');
    }
    _setLoading(false);
  }
  Future<void> search(String query) async {
    if (!_isServerAvailable || query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _setLoading(true);
    try {
      final results = await parserAPI.search(query);
      _searchResults = results.map((json) => ParserItem.fromJson(json)).toList();
    } catch (e) {
      _setError('Ошибка поиска: $e');
    }
    _setLoading(false);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}