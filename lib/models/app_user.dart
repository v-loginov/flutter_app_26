import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.name,
    required this.city,
    this.avatarPath,
    this.bio = '',
  });

  final String id;
  final String name;
  final String city;
  final String? avatarPath;
  final String bio;

  AppUser copyWith({
    String? id,
    String? name,
    String? city,
    String? avatarPath,
    String? bio,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      city: city ?? this.city,
      avatarPath: avatarPath ?? this.avatarPath,
      bio: bio ?? this.bio,
    );
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      name: json['name'] as String,
      city: _normalizeCity(json['city'] as String),
      avatarPath: json['avatarPath'] as String?,
      bio: (json['bio'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'city': city,
      'avatarPath': avatarPath,
      'bio': bio,
    };
  }

  @override
  List<Object?> get props => [id, name, city, avatarPath, bio];

  static String _normalizeCity(String city) {
    return switch (city) {
      'Moscow' => 'Москва',
      'Saint Petersburg' => 'Санкт-Петербург',
      'Kazan' => 'Казань',
      'Sochi' => 'Сочи',
      _ => city,
    };
  }
}
