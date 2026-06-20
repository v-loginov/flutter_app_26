part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthLoggedIn extends AuthEvent {
  const AuthLoggedIn({required this.name, required this.city});

  final String name;
  final String city;

  @override
  List<Object?> get props => [name, city];
}

class AuthProfileUpdated extends AuthEvent {
  const AuthProfileUpdated({
    required this.name,
    required this.city,
    required this.bio,
    this.avatarPath,
  });

  final String name;
  final String city;
  final String bio;
  final String? avatarPath;

  @override
  List<Object?> get props => [name, city, bio, avatarPath];
}

class AuthLoggedOut extends AuthEvent {
  const AuthLoggedOut();
}
