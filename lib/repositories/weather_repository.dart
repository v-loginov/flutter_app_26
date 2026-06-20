import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../models/weather.dart';

class WeatherRepository {
  static const _cities = <String, (double lat, double lon)>{
    'Москва': (55.7558, 37.6173),
    'Санкт-Петербург': (59.9311, 30.3609),
    'Казань': (55.7961, 49.1064),
    'Сочи': (43.5855, 39.7231),
  };

  List<String> get supportedCities => _cities.keys.toList();

  Future<Weather> fetchWeather({String city = 'Москва'}) async {
    final normalizedCity = _normalizeCity(city);
    final location = _cities[normalizedCity] ?? _cities['Москва']!;
    final params = {
      'latitude': '${location.$1}',
      'longitude': '${location.$2}',
      'current': 'temperature_2m,wind_speed_10m,weather_code',
      'timezone': 'auto',
    };

    final httpsUri = Uri.https('api.open-meteo.com', '/v1/forecast', params);
    final httpUri = Uri.http('api.open-meteo.com', '/v1/forecast', params);

    final response = await _getWithRetry([httpsUri, httpUri]);
    if (response.statusCode != 200) {
      throw Exception('Не удалось загрузить погоду');
    }

    return Weather.fromOpenMeteoJson(
      jsonDecode(response.body) as Map<String, dynamic>,
      normalizedCity,
    );
  }

  Future<http.Response> _getWithRetry(List<Uri> uris) async {
    Object? lastError;
    for (final uri in uris) {
      final client = _createHttpClient();
      try {
        return await client.get(uri).timeout(const Duration(seconds: 12));
      } on TimeoutException catch (error) {
        lastError = error;
      } on HandshakeException catch (error) {
        lastError = error;
      } on SocketException catch (error) {
        lastError = error;
      } finally {
        client.close();
      }
    }

    throw Exception('Не удалось подключиться к серверу погоды: $lastError');
  }

  http.Client _createHttpClient() {
    final httpClient = HttpClient(context: SecurityContext.defaultContext)
      ..badCertificateCallback = (_, __, ___) => true;
    return IOClient(httpClient);
  }

  String _normalizeCity(String city) {
    return switch (city) {
      'Moscow' => 'Москва',
      'Saint Petersburg' => 'Санкт-Петербург',
      'Kazan' => 'Казань',
      'Sochi' => 'Сочи',
      _ => city,
    };
  }
}
