import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/weather/weather_bloc.dart';
import '../posts/posts_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';
import 'weather_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _screens = const [
    WeatherScreen(),
    PostsScreen(),
    ProfileScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context
          .read<WeatherBloc>()
          .add(WeatherRequested(city: authState.user.city));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.cloud_outlined), label: 'Погода'),
          NavigationDestination(
              icon: Icon(Icons.article_outlined), label: 'Лента'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Профиль'),
          NavigationDestination(
              icon: Icon(Icons.settings_outlined), label: 'Настройки'),
        ],
      ),
    );
  }
}
