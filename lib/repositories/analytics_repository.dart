import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

class AnalyticsRepository {
  AnalyticsRepository({FirebaseAnalytics? analytics})
      : _analytics = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;

  Future<void> logLogin(String city) {
    return _safeLogEvent(
      name: 'demo_login',
      parameters: {'city': city},
    );
  }

  Future<void> logWeatherRefresh(String city) {
    return _safeLogEvent(
      name: 'weather_refresh',
      parameters: {'city': city},
    );
  }

  Future<void> logPostCreated(String city) {
    return _safeLogEvent(
      name: 'weather_post_created',
      parameters: {'city': city},
    );
  }

  Future<void> _safeLogEvent({
    required String name,
    required Map<String, Object> parameters,
  }) async {
    try {
      await _analytics.logEvent(name: name, parameters: parameters);
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Firebase Analytics skipped: $error');
      }
    }
  }
}
