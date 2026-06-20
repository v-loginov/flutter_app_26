import 'package:flutter/material.dart';

import '../models/weather_post.dart';
import 'app_avatar.dart';

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.onAuthorTap,
  });

  final WeatherPost post;
  final VoidCallback onAuthorTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: onAuthorTap,
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  AppAvatar(
                    name: post.author.name,
                    avatarPath: post.author.avatarPath,
                    radius: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.author.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          post.author.city,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text('${post.weather.temperature.round()}°C'),
                ],
              ),
            ),
            const Divider(height: 24),
            Text(post.comment),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                Chip(label: Text(post.weather.description)),
                Chip(
                    label: Text(
                        'Ветер ${post.weather.windSpeed.toStringAsFixed(1)} м/с')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
