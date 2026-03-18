import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'api_client.dart';
import '../models/user.dart';
import '../utils/storage.dart';

class UserService {
  final ApiClient _apiClient = ApiClient();
  // Убираем baseUrl, используем только _apiClient

  Future<User> fetchUserData() async {
    try {
      final response = await _apiClient.get('/user/profile');
      final data = jsonDecode(response.body);
      final user = User.fromJson(data['user']);

      await Storage.saveUser(user);

      return user;
    } catch (e) {
      final cached = await Storage.getUser();
      if (cached != null) return cached;
      throw Exception('Не удалось загрузить данные пользователя');
    }
  }

  Future<User> updateProfile({
    String? name,
    String? phone,
  }) async {
    try {
      final response = await _apiClient.put(
        '/user/profile',
        body: {
          'name': name,
          'phone': phone,
        },
      );

      final data = jsonDecode(response.body);
      final updatedUser = User.fromJson(data['user']);

      await Storage.saveUser(updatedUser);

      return updatedUser;
    } catch (e) {
      throw Exception('Ошибка обновления профиля: $e');
    }
  }

  Future<String> uploadAvatar(File imageFile) async {
    try {
      var stream = http.ByteStream(imageFile.openRead());
      var length = await imageFile.length();

      var multipartFile = http.MultipartFile(
        'avatar',
        stream,
        length,
        filename: imageFile.path.split('/').last,
      );

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiClient.baseUrl}/user/avatar'), // используем static baseUrl
      );

      request.headers.addAll(await _apiClient.headers); // ✅ используем геттер
      request.files.add(multipartFile);

      final response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final data = jsonDecode(responseBody);
        return data['avatar_url'];
      } else {
        throw Exception('Ошибка загрузки');
      }
    } catch (e) {
      throw Exception('Ошибка загрузки аватара: $e');
    }
  }

  Future<void> deleteAvatar() async {
    try {
      await _apiClient.delete('/user/avatar');

      final currentUser = await Storage.getUser();
      if (currentUser != null) {
        final updated = currentUser.copyWith(avatarUrl: null);
        await Storage.saveUser(updated);
      }
    } catch (e) {
      throw Exception('Ошибка удаления аватара: $e');
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _apiClient.post(
        '/user/change-password',
        body: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );
    } catch (e) {
      throw Exception('Ошибка смены пароля: $e');
    }
  }
}

final userService = UserService();