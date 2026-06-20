import 'package:flutter/material.dart';

import '../models/weather.dart';

class WeatherSummaryCard extends StatelessWidget {
  const WeatherSummaryCard({
    super.key,
    required this.weather,
    this.actions,
  });

  final Weather weather;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.wb_cloudy_outlined, color: colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    weather.city,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Text(
                  '${weather.temperature.round()}°C',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(weather.description),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.air, size: 18),
                const SizedBox(width: 6),
                Text('Ветер ${weather.windSpeed.toStringAsFixed(1)} м/с'),
              ],
            ),
            if (actions != null) ...[
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 8, children: actions!),
            ],
          ],
        ),
      ),
    );
  }
}
