import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/auth/auth_bloc.dart';
import 'blocs/posts/posts_bloc.dart';
import 'blocs/weather/weather_bloc.dart';
import 'firebase_options.dart';
import 'repositories/analytics_repository.dart';
import 'repositories/local_storage_repository.dart';
import 'repositories/weather_repository.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final localStorage = LocalStorageRepository();
  await localStorage.init();

  runApp(
    WeatherSocialApp(
      localStorage: localStorage,
      weatherRepository: WeatherRepository(),
      analyticsRepository: AnalyticsRepository(),
    ),
  );
}

class WeatherSocialApp extends StatelessWidget {
  const WeatherSocialApp({
    super.key,
    required this.localStorage,
    required this.weatherRepository,
    required this.analyticsRepository,
  });

  final LocalStorageRepository localStorage;
  final WeatherRepository weatherRepository;
  final AnalyticsRepository analyticsRepository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: localStorage),
        RepositoryProvider.value(value: weatherRepository),
        RepositoryProvider.value(value: analyticsRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AuthBloc(
              localStorage: localStorage,
              analytics: analyticsRepository,
            )..add(const AuthStarted()),
          ),
          BlocProvider(
            create: (_) => WeatherBloc(
              weatherRepository: weatherRepository,
              analytics: analyticsRepository,
            )..add(const WeatherRequested()),
          ),
          BlocProvider(
            create: (_) => PostsBloc(
              localStorage: localStorage,
              analytics: analyticsRepository,
            )..add(const PostsStarted()),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Погода',
          theme: ThemeData(
            colorScheme:
                ColorScheme.fromSeed(seedColor: const Color(0xFF1769AA)),
            useMaterial3: true,
            inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(),
            ),
          ),
          home: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is AuthAuthenticated) {
                return const MainShell();
              }
              return const LoginScreen();
            },
          ),
        ),
      ),
    );
  }
}
