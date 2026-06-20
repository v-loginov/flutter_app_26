import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather_social/models/app_user.dart';
import 'package:flutter_weather_social/models/weather.dart';
import 'package:flutter_weather_social/models/weather_post.dart';

void main() {
  test('weather post serializes and deserializes', () {
    final post = WeatherPost(
      id: '1',
      author: const AppUser(id: 'u1', name: 'Анна', city: 'Москва'),
      weather: Weather(
        city: 'Москва',
        temperature: 20,
        windSpeed: 3.5,
        description: 'Ясно',
        fetchedAt: DateTime(2026, 5, 21, 12),
      ),
      comment: 'Отличная погода',
      createdAt: DateTime(2026, 5, 21, 13),
    );

    final restored = WeatherPost.fromJson(post.toJson());

    expect(restored, post);
  });
}
