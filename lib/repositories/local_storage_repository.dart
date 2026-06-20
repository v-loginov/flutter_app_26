import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import '../models/weather.dart';
import '../models/weather_post.dart';

class LocalStorageRepository {
  static const _userKey = 'current_user';
  static const _postsKey = 'weather_posts';
  static const _storageVersionKey = 'storage_version';
  static const _currentStorageVersion = 6;

  late final SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _resetLegacyStorageIfNeeded();
  }

  Future<void> _resetLegacyStorageIfNeeded() async {
    final version = _prefs.getInt(_storageVersionKey);
    if (version == _currentStorageVersion) return;
    await _prefs.remove(_userKey);
    await _prefs.remove(_postsKey);
    await _prefs.setInt(_storageVersionKey, _currentStorageVersion);
  }

  AppUser? getCurrentUser() {
    final raw = _prefs.getString(_userKey);
    if (raw == null) return null;
    return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveCurrentUser(AppUser user) {
    return _prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<void> clearCurrentUser() {
    return _prefs.remove(_userKey);
  }

  List<WeatherPost> getPosts() {
    final raw = _prefs.getString(_postsKey);
    if (raw == null) return _seedPosts();
    final list = jsonDecode(raw) as List<dynamic>;
    final posts = list
        .map((item) => WeatherPost.fromJson(item as Map<String, dynamic>))
        .toList();
    if (posts.any((post) => post.id.startsWith('seed_'))) {
      return [
        ..._seedPosts(),
        ...posts.where((post) => !post.id.startsWith('seed_')),
      ];
    }
    return posts;
  }

  Future<void> savePosts(List<WeatherPost> posts) {
    final raw = posts.map((post) => post.toJson()).toList();
    return _prefs.setString(_postsKey, jsonEncode(raw));
  }

  List<WeatherPost> _seedPosts() {
    const admin = AppUser(
      id: 'user_админ',
      name: 'Админ',
      city: 'Москва',
      bio: 'Проверяю прогнозы и порядок в ленте.',
    );
    const victor = AppUser(
      id: 'user_виктор',
      name: 'Виктор',
      city: 'Санкт-Петербург',
      bio: 'Слежу за ветром перед велопрогулками.',
    );
    const test = AppUser(
      id: 'user_тест',
      name: 'Тест',
      city: 'Казань',
      bio: 'Публикую тестовые заметки о погоде.',
    );

    return [
      WeatherPost(
        id: 'seed_1',
        author: admin,
        weather: Weather(
          city: 'Москва',
          temperature: 17,
          windSpeed: 4.2,
          description: 'Переменная облачность',
          fetchedAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        comment: 'Сегодня отличный день, чтобы взять зонт на всякий случай.',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      WeatherPost(
        id: 'seed_2',
        author: victor,
        weather: Weather(
          city: 'Санкт-Петербург',
          temperature: 14,
          windSpeed: 6.8,
          description: 'Дождь',
          fetchedAt: DateTime.now().subtract(const Duration(hours: 7)),
        ),
        comment: 'Ветер бодрый, но на набережной красиво.',
        createdAt: DateTime.now().subtract(const Duration(hours: 7)),
      ),
      WeatherPost(
        id: 'seed_3',
        author: test,
        weather: Weather(
          city: 'Казань',
          temperature: 19,
          windSpeed: 3.1,
          description: 'Ясно',
          fetchedAt: DateTime.now().subtract(const Duration(hours: 10)),
        ),
        comment: 'Тестовая запись: прогноз выглядит стабильно.',
        createdAt: DateTime.now().subtract(const Duration(hours: 10)),
      ),
    ];
  }
}
