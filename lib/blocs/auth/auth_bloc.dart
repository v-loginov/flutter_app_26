import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/app_user.dart';
import '../../repositories/analytics_repository.dart';
import '../../repositories/local_storage_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required LocalStorageRepository localStorage,
    required AnalyticsRepository analytics,
  })  : _localStorage = localStorage,
        _analytics = analytics,
        super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoggedIn>(_onLoggedIn);
    on<AuthProfileUpdated>(_onProfileUpdated);
    on<AuthLoggedOut>(_onLoggedOut);
  }

  final LocalStorageRepository _localStorage;
  final AnalyticsRepository _analytics;

  void _onStarted(AuthStarted event, Emitter<AuthState> emit) {
    final user = _localStorage.getCurrentUser();
    if (user == null) {
      emit(const AuthUnauthenticated());
    } else {
      emit(AuthAuthenticated(user));
    }
  }

  Future<void> _onLoggedIn(AuthLoggedIn event, Emitter<AuthState> emit) async {
    final name = event.name.trim();
    final user = AppUser(
      id: _buildUserId(name),
      name: name,
      city: event.city,
      bio: 'Публикую наблюдения за погодой.',
    );
    await _localStorage.saveCurrentUser(user);
    await _analytics.logLogin(user.city);
    emit(AuthAuthenticated(user));
  }

  Future<void> _onProfileUpdated(
    AuthProfileUpdated event,
    Emitter<AuthState> emit,
  ) async {
    final state = this.state;
    if (state is! AuthAuthenticated) return;
    final updated = state.user.copyWith(
      name: event.name,
      city: event.city,
      avatarPath: event.avatarPath,
      bio: event.bio,
    );
    await _localStorage.saveCurrentUser(updated);
    emit(AuthAuthenticated(updated));
  }

  Future<void> _onLoggedOut(
      AuthLoggedOut event, Emitter<AuthState> emit) async {
    await _localStorage.clearCurrentUser();
    emit(const AuthUnauthenticated());
  }

  String _buildUserId(String name) {
    final normalized = name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'[^a-zа-яё0-9_]'), '');
    return 'user_${normalized.isEmpty ? 'guest' : normalized}';
  }
}
