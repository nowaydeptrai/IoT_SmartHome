import 'package:flutter/foundation.dart';

class ApiConfig {
  static const int port = 8080;

  // Change this to your PC's LAN IP when testing on a physical device
  // e.g., 'http://192.168.1.10:8080'
  static const String physicalDeviceIp = '192.168.1.211';

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:$port';
    }
    
    // For local development on physical device or simulator
    if (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS) {
      return 'http://$physicalDeviceIp:$port';
    }

    return 'http://localhost:$port';
  }
}
