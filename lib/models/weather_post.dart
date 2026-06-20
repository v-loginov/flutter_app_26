import 'package:equatable/equatable.dart';

import 'app_user.dart';
import 'weather.dart';

class WeatherPost extends Equatable {
  const WeatherPost({
    required this.id,
    required this.author,
    required this.weather,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final AppUser author;
  final Weather weather;
  final String comment;
  final DateTime createdAt;

  factory WeatherPost.fromJson(Map<String, dynamic> json) {
    return WeatherPost(
      id: json['id'] as String,
      author: AppUser.fromJson(json['author'] as Map<String, dynamic>),
      weather: Weather.fromJson(json['weather'] as Map<String, dynamic>),
      comment: json['comment'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author': author.toJson(),
      'weather': weather.toJson(),
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, author, weather, comment, createdAt];
}
