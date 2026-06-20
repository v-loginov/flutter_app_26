import 'package:equatable/equatable.dart';

class Weather extends Equatable {
  const Weather({
    required this.city,
    required this.temperature,
    required this.windSpeed,
    required this.description,
    required this.fetchedAt,
  });

  final String city;
  final double temperature;
  final double windSpeed;
  final String description;
  final DateTime fetchedAt;

  factory Weather.fromOpenMeteoJson(Map<String, dynamic> json, String city) {
    final current = json['current'] as Map<String, dynamic>;
    return Weather(
      city: city,
      temperature: (current['temperature_2m'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      description: _weatherCodeToText((current['weather_code'] as num).toInt()),
      fetchedAt: DateTime.parse(current['time'] as String),
    );
  }

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      city: _normalizeCity(json['city'] as String),
      temperature: (json['temperature'] as num).toDouble(),
      windSpeed: (json['windSpeed'] as num).toDouble(),
      description: json['description'] as String,
      fetchedAt: DateTime.parse(json['fetchedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'city': city,
      'temperature': temperature,
      'windSpeed': windSpeed,
      'description': description,
      'fetchedAt': fetchedAt.toIso8601String(),
    };
  }

  static String _weatherCodeToText(int code) {
    if (code == 0) return 'Ясно';
    if ([1, 2, 3].contains(code)) return 'Переменная облачность';
    if ([45, 48].contains(code)) return 'Туман';
    if ([51, 53, 55, 61, 63, 65, 80, 81, 82].contains(code)) return 'Дождь';
    if ([71, 73, 75, 77, 85, 86].contains(code)) return 'Снег';
    if ([95, 96, 99].contains(code)) return 'Гроза';
    return 'Погода меняется';
  }

  static String _normalizeCity(String city) {
    return switch (city) {
      'Moscow' => 'Москва',
      'Saint Petersburg' => 'Санкт-Петербург',
      'Kazan' => 'Казань',
      'Sochi' => 'Сочи',
      _ => city,
    };
  }

  @override
  List<Object?> get props =>
      [city, temperature, windSpeed, description, fetchedAt];
}
