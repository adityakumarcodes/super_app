import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  static const _defaultAndroidApiUrl = 'https://aloha-qmfq.onrender.com/api';
  static const _defaultLocalApiUrl = 'http://localhost:3000/api';

  static const _configuredApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: _defaultAndroidApiUrl,
  );

  static const requestTimeout = Duration(seconds: 15);

  static String get apiBaseUrl {
    final configured = _configuredApiBaseUrl.trim();
    final url = configured.isNotEmpty
        ? configured
        : (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        ? _defaultAndroidApiUrl
        : _defaultLocalApiUrl;

    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  static String get authBaseUrl => '$apiBaseUrl/auth';
  static String get notesUrl => '$apiBaseUrl/notes/';
}
