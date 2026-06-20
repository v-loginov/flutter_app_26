import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/app_user.dart';
import '../../models/weather.dart';
import '../../models/weather_post.dart';
import '../../repositories/analytics_repository.dart';
import '../../repositories/local_storage_repository.dart';

part 'posts_event.dart';
part 'posts_state.dart';

class PostsBloc extends Bloc<PostsEvent, PostsState> {
  PostsBloc({
    required LocalStorageRepository localStorage,
    required AnalyticsRepository analytics,
  })  : _localStorage = localStorage,
        _analytics = analytics,
        super(const PostsInitial()) {
    on<PostsStarted>(_onStarted);
    on<PostCreated>(_onPostCreated);
  }

  final LocalStorageRepository _localStorage;
  final AnalyticsRepository _analytics;

  void _onStarted(PostsStarted event, Emitter<PostsState> emit) {
    emit(PostsLoaded(_localStorage.getPosts()));
  }

  Future<void> _onPostCreated(
      PostCreated event, Emitter<PostsState> emit) async {
    final state = this.state;
    final currentPosts =
        state is PostsLoaded ? state.posts : _localStorage.getPosts();
    final post = WeatherPost(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      author: event.author,
      weather: event.weather,
      comment: event.comment.trim(),
      createdAt: DateTime.now(),
    );
    final updated = [post, ...currentPosts];
    await _localStorage.savePosts(updated);
    await _analytics.logPostCreated(event.weather.city);
    emit(PostsLoaded(updated));
  }
}
