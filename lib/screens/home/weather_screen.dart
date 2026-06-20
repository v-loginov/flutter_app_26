import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/weather/weather_bloc.dart';
import '../../models/weather.dart';
import '../../repositories/weather_repository.dart';
import '../../widgets/weather_summary_card.dart';
import '../details/weather_details_screen.dart';
import '../posts/create_post_screen.dart';

class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Погода'),
        actions: [
          IconButton(
            tooltip: 'О приложении',
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'Погода',
              applicationVersion: '1.0.0',
              applicationIcon: const Icon(Icons.cloud_queue),
              children: const [
                Text(
                    'Учебное Flutter-приложение с BLoC, HTTP, локальным хранением и Firebase Analytics.'),
              ],
            ),
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: BlocBuilder<WeatherBloc, WeatherState>(
        builder: (context, state) {
          if (state is WeatherLoading || state is WeatherInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is WeatherFailure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => context
                          .read<WeatherBloc>()
                          .add(const WeatherRequested()),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Повторить'),
                    ),
                  ],
                ),
              ),
            );
          }
          final weather = (state as WeatherLoaded).weather;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              WeatherSummaryCard(
                weather: weather,
                actions: [
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CreatePostScreen(weather: weather),
                      ),
                    ),
                    icon: const Icon(Icons.add_comment_outlined),
                    label: const Text('Опубликовать'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => WeatherDetailsScreen(weather: weather),
                      ),
                    ),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Подробнее'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _CitySelector(currentCity: weather.city),
              const SizedBox(height: 16),
              _DailyAdviceCard(weather: weather),
            ],
          );
        },
      ),
    );
  }
}

class _CitySelector extends StatelessWidget {
  const _CitySelector({required this.currentCity});

  final String currentCity;

  @override
  Widget build(BuildContext context) {
    final cities = context.read<WeatherRepository>().supportedCities;
    final user = context.select<AuthBloc, AuthAuthenticated?>(
      (bloc) => bloc.state is AuthAuthenticated
          ? bloc.state as AuthAuthenticated
          : null,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Город', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: currentCity,
              decoration:
                  const InputDecoration(prefixIcon: Icon(Icons.place_outlined)),
              items: cities
                  .map((city) =>
                      DropdownMenuItem(value: city, child: Text(city)))
                  .toList(),
              onChanged: (city) {
                if (city == null) return;
                context.read<WeatherBloc>().add(WeatherRequested(city: city));
                if (user != null) {
                  context.read<AuthBloc>().add(
                        AuthProfileUpdated(
                          name: user.user.name,
                          city: city,
                          bio: user.user.bio,
                          avatarPath: user.user.avatarPath,
                        ),
                      );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyAdviceCard extends StatelessWidget {
  const _DailyAdviceCard({required this.weather});

  final Weather weather;

  @override
  Widget build(BuildContext context) {
    final advice = _buildAdvice();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.tips_and_updates_outlined,
                color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Совет дня',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(advice),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _buildAdvice() {
    final description = weather.description.toString().toLowerCase();
    if (description.contains('дожд')) {
      return 'Возьмите зонт и выберите обувь, которой не страшны лужи.';
    }
    if (description.contains('снег')) {
      return 'Лучше выйти немного раньше: на дорогах может быть скользко.';
    }
    if (description.contains('гроз')) {
      return 'Постарайтесь не планировать долгие прогулки и держитесь ближе к укрытию.';
    }
    if (weather.windSpeed >= 6) {
      return 'Сегодня ветрено, поэтому легкая куртка будет кстати.';
    }
    if (weather.temperature >= 25) {
      return 'Пейте больше воды и не забывайте про защиту от солнца.';
    }
    if (weather.temperature <= 5) {
      return 'Оденьтесь теплее: температура близка к зимней.';
    }
    return 'Погода спокойная: хороший день, чтобы прогуляться и сделать свежую запись.';
  }
}
