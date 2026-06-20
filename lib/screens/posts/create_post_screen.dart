import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/posts/posts_bloc.dart';
import '../../models/weather.dart';
import '../../widgets/weather_summary_card.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key, required this.weather});

  final Weather weather;

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новая запись')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WeatherSummaryCard(weather: widget.weather),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            minLines: 4,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: 'Комментарий по погоде',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _publish,
            icon: const Icon(Icons.publish_outlined),
            label: const Text('Опубликовать'),
          ),
        ],
      ),
    );
  }

  Future<void> _publish() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return;
    if (_controller.text.trim().isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Добавьте комментарий'),
          content:
              const Text('Запись должна содержать ваше впечатление о погоде.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Понятно'),
            ),
          ],
        ),
      );
      return;
    }

    context.read<PostsBloc>().add(
          PostCreated(
            author: authState.user,
            weather: widget.weather,
            comment: _controller.text,
          ),
        );
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Запись опубликована')),
    );
  }
}
