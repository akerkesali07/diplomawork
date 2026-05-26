import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _override =
      String.fromEnvironment('API_BASE_URL', defaultValue: '');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    // Production URL (Render). Replace after deploy.
    const prod = 'https://eduspace-backend.onrender.com/api';
    if (kReleaseMode) return prod;

    // Local development
    if (kIsWeb) return 'http://localhost:3000/api';
    if (Platform.isAndroid) return 'http://10.0.2.2:3000/api'; // Android emulator → host
    return 'http://localhost:3000/api'; // iOS sim / desktop
  }
}
