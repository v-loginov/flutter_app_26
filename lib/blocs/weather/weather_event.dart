part of 'weather_bloc.dart';

sealed class WeatherEvent extends Equatable {
  const WeatherEvent();

  @override
  List<Object?> get props => [];
}

class WeatherRequested extends WeatherEvent {
  const WeatherRequested({this.city = 'Москва'});

  final String city;

  @override
  List<Object?> get props => [city];
}
