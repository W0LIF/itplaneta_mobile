import 'dart:convert';
import 'api_client.dart';
import '../models/achievement.dart';
import '../utils/storage.dart';

class AchievementService {
  final ApiClient _apiClient = ApiClient();

  // 1. ПОЛУЧЕНИЕ ВСЕХ ДОСТИЖЕНИЙ
  Future<List<Achievement>> getAchievements() async {
    try {
      final response = await _apiClient.get('/user/achievements');
      final data = jsonDecode(response.body);

      return (data['achievements'] as List)
          .map((json) => Achievement.fromJson(json))
          .toList();
    } catch (e) {

      return await Storage.getAchievements() ?? [];
    }
  }

  Future<Map<String, int>> getStats() async {
    try {
      final response = await _apiClient.get('/user/stats');
      final data = jsonDecode(response.body);

      final stats = <String, int>{
        'query_count': data['query_count'] ?? 0,
        'streak_days': data['streak_days'] ?? 0,
        'total_days': data['total_days'] ?? 0,
        'achievements_count': data['achievements_count'] ?? 0,
      };

      await Storage.saveStats(stats.map((key, value) => MapEntry(key, value as dynamic)));

      return stats;
    } catch (e) {

      final cachedStats = await Storage.getStats();
      if (cachedStats != null) {
        return {
          'query_count': cachedStats['query_count'] as int? ?? 0,
          'streak_days': cachedStats['streak_days'] as int? ?? 0,
          'total_days': cachedStats['total_days'] as int? ?? 0,
          'achievements_count': cachedStats['achievements_count'] as int? ?? 0,
        };
      }

      return {
        'query_count': 0,
        'streak_days': 0,
        'total_days': 0,
        'achievements_count': 0,
      };
    }
  }

  Future<Map<String, dynamic>> sendBotQuery(String query) async {
    try {
      final response = await _apiClient.post(
        '/bot/query',
        body: {'query': query},
      );

      final data = jsonDecode(response.body);

      await Storage.addToHistory({
        'query': query,
        'response': data['response'],
        'timestamp': DateTime.now().toIso8601String(),
      });

      return {
        'response': data['response'],
        'query_count': data['query_count'],
        'new_achievements': data['new_achievements'] != null
            ? (data['new_achievements'] as List)
            .map((json) => Achievement.fromJson(json))
            .toList()
            : [],
      };
    } catch (e) {
      throw Exception('Ошибка отправки запроса: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getQueryHistory() async {
    try {
      final response = await _apiClient.get('/bot/history');
      final data = jsonDecode(response.body);

      final history = (data['history'] as List).map((item) => {
        'query': item['query'],
        'response': item['response'],
        'timestamp': DateTime.parse(item['created_at']),
      }).toList();


      await Storage.saveHistory(history);

      return history;
    } catch (e) {

      return await Storage.getHistory();
    }
  }
}

final achievementService = AchievementService();