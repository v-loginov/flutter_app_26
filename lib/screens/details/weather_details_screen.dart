import 'package:flutter/material.dart';

import '../../models/weather.dart';
import '../../widgets/weather_summary_card.dart';

class WeatherDetailsScreen extends StatelessWidget {
  const WeatherDetailsScreen({super.key, required this.weather});

  final Weather weather;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Детали погоды')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WeatherSummaryCard(weather: weather),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.thermostat),
            title: const Text('Температура'),
            subtitle: Text('${weather.temperature.toStringAsFixed(1)} °C'),
          ),
          ListTile(
            leading: const Icon(Icons.air),
            title: const Text('Скорость ветра'),
            subtitle: Text('${weather.windSpeed.toStringAsFixed(1)} м/с'),
          ),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Время обновления'),
            subtitle: Text(weather.fetchedAt.toLocal().toString()),
          ),
        ],
      ),
    );
  }
}
