part of 'posts_bloc.dart';

sealed class PostsState extends Equatable {
  const PostsState();

  @override
  List<Object?> get props => [];
}

class PostsInitial extends PostsState {
  const PostsInitial();
}

class PostsLoaded extends PostsState {
  const PostsLoaded(this.posts);

  final List<WeatherPost> posts;

  @override
  List<Object?> get props => [posts];
}
