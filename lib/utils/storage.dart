import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/achievement.dart';

class Storage {
  static const String _keyUser = 'user_data';
  static const String _keyStats = 'user_stats';
  static const String _keyHistory = 'query_history';
  static const String _keyAchievements = 'achievements';
  static const int _maxHistoryItems = 100;
  static const String _keyCurrentCity = 'current_city';

  static Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUser, jsonEncode(user.toJson()));
  }

  static Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_keyUser);
    if (data != null) {
      return User.fromJson(jsonDecode(data));
    }
    return null;
  }

  static Future<void> saveStats(Map<String, dynamic> stats) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyStats, jsonEncode(stats));
  }

  static Future<Map<String, dynamic>?> getStats() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_keyStats);
    if (data != null) {
      return Map<String, dynamic>.from(jsonDecode(data));
    }
    return null;
  }

  static Future<void> addToHistory(Map<String, dynamic> item) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getHistory();

    history.insert(0, item);
    if (history.length > _maxHistoryItems) {
      history.removeRange(_maxHistoryItems, history.length);
    }

    await prefs.setString(_keyHistory, jsonEncode(history));
  }

  static Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_keyHistory);
    if (data != null) {
      return List<Map<String, dynamic>>.from(jsonDecode(data));
    }
    return [];
  }

  static Future<void> saveHistory(List<Map<String, dynamic>> history) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyHistory, jsonEncode(history));
  }

  static Future<void> saveAchievements(List<Achievement> achievements) async {
    final prefs = await SharedPreferences.getInstance();
    final data = achievements.map((a) => {
      'id': a.id,
      'isUnlocked': a.isUnlocked,
      'unlockedAt': a.unlockedAt?.toIso8601String(),
      'progress': a.progress,
    }).toList();
    await prefs.setString(_keyAchievements, jsonEncode(data));
  }

  static Future<List<Achievement>?> getAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_keyAchievements);
    if (data != null) {
      final List list = jsonDecode(data);
      return list.map((json) => Achievement.fromJson(json)).toList();
    }
    return null;
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<void> saveCurrentCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCurrentCity, city);
  }

  static Future<String?> getCurrentCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCurrentCity);
  }
}