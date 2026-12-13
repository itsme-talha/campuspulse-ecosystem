import 'package:flutter/foundation.dart';

class ApiConfig {
  static const int port = 5500;

  /// Works on Web (localhost) AND physical Android phone over USB
  /// once `adb reverse tcp:5500 tcp:5500` is active.
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:$port/api';
    }
    return 'http://127.0.0.1:$port/api';
  }
}
