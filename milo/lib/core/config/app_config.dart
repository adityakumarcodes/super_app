import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  static const apiBaseUrl = !kIsWeb
      ? String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'https://aloha-qmfq.onrender.com/api',
        )
      : 'http://localhost:3000/api';

  static const requestTimeout = Duration(seconds: 15);

  static const authBaseUrl = '$apiBaseUrl/auth';
  static const notesUrl = '$apiBaseUrl/notes/';
}
