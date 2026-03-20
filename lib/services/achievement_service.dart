import 'dart:convert';
import 'api_client.dart';
import '../models/achievement.dart';
import '../utils/storage.dart';

class AchievementService {
  final ApiClient _apiClient = ApiClient();

  Future<List<Achievement>> getAchievements() async {
    try {
      final response = await _apiClient.get('/user/achievements');
      final data = jsonDecode(response.body);

      return (data['achievements'] as List)
          .map((json) => Achievement.fromJson(json))
          .toList();
    } catch (e) {
      print('Error getting achievements: $e');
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
      print('Error getting stats: $e');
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

  Future<Map<String, dynamic>> sendBotQuery(String query, String city) async {
    try {
      print('🚀 Sending query to server: $query, city: $city');

      final response = await _apiClient.post(
        '/bot/query',
        body: {'query': query, 'city': city},
      );

      print('✅ Server response status: ${response.statusCode}');
      final data = jsonDecode(response.body);
      print('✅ Server response keys: ${data.keys}');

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
      print('❌ Error in sendBotQuery: $e');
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
      print('Error getting history: $e');
      return await Storage.getHistory();
    }
  }
}

final achievementService = AchievementService();