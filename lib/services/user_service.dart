import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'api_client.dart';
import '../models/user.dart';
import '../utils/storage.dart';

class UserService {
  final ApiClient _apiClient = ApiClient();

  // 1. ЗАГРУЗКА ДАННЫХ ПОЛЬЗОВАТЕЛЯ
  Future<User> fetchUserData() async {
    try {
      final response = await _apiClient.get('/user/profile');
      final data = jsonDecode(response.body);
      final user = User.fromJson(data['user']);

      // Сохраняем в кэш
      await Storage.saveUser(user);

      return user;
    } catch (e) {
      // При ошибке пробуем загрузить из кэша
      final cached = await Storage.getUser();
      if (cached != null) return cached;
      throw Exception('Не удалось загрузить данные пользователя');
    }
  }

  // 2. ОБНОВЛЕНИЕ ДАННЫХ ПОЛЬЗОВАТЕЛЯ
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

      // Обновляем кэш
      await Storage.saveUser(updatedUser);

      return updatedUser;
    } catch (e) {
      throw Exception('Ошибка обновления профиля: $e');
    }
  }

  // 3. ЗАГРУЗКА АВАТАРА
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

      final response = await _apiClient.postMultipart(
        '/user/avatar',
        fields: {},
        files: [multipartFile],
      );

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

  // 4. УДАЛЕНИЕ АВАТАРА
  Future<void> deleteAvatar() async {
    try {
      await _apiClient.delete('/user/avatar');

      // Обновляем кэш (удаляем ссылку на аватар)
      final currentUser = await Storage.getUser();
      if (currentUser != null) {
        final updated = currentUser.copyWith(avatarUrl: null);
        await Storage.saveUser(updated);
      }
    } catch (e) {
      throw Exception('Ошибка удаления аватара: $e');
    }
  }

  // 5. ИЗМЕНЕНИЕ ПАРОЛЯ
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