part of 'posts_bloc.dart';

sealed class PostsEvent extends Equatable {
  const PostsEvent();

  @override
  List<Object?> get props => [];
}

class PostsStarted extends PostsEvent {
  const PostsStarted();
}

class PostCreated extends PostsEvent {
  const PostCreated({
    required this.author,
    required this.weather,
    required this.comment,
  });

  final AppUser author;
  final Weather weather;
  final String comment;

  @override
  List<Object?> get props => [author, weather, comment];
}
