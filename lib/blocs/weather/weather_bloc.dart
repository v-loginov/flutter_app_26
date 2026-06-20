import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/weather.dart';
import '../../repositories/analytics_repository.dart';
import '../../repositories/weather_repository.dart';

part 'weather_event.dart';
part 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  WeatherBloc({
    required WeatherRepository weatherRepository,
    required AnalyticsRepository analytics,
  })  : _weatherRepository = weatherRepository,
        _analytics = analytics,
        super(const WeatherInitial()) {
    on<WeatherRequested>(_onRequested);
  }

  final WeatherRepository _weatherRepository;
  final AnalyticsRepository _analytics;

  Future<void> _onRequested(
    WeatherRequested event,
    Emitter<WeatherState> emit,
  ) async {
    emit(const WeatherLoading());
    try {
      final weather = await _weatherRepository.fetchWeather(city: event.city);
      await _analytics.logWeatherRefresh(weather.city);
      emit(WeatherLoaded(weather));
    } catch (error) {
      emit(WeatherFailure(error.toString()));
    }
  }
}
