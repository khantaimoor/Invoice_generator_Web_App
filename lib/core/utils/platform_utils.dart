import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

/// Platform detection utilities for cross-platform compatibility
class PlatformUtils {
  /// Check if running on web
  static bool get isWeb => kIsWeb;

  /// Check if running on mobile (iOS or Android)
  static bool get isMobile => !kIsWeb && (isAndroid || isIOS);

  /// Check if running on Android
  static bool get isAndroid {
    try {
      return !kIsWeb && Platform.isAndroid;
    } catch (e) {
      return false;
    }
  }

  /// Check if running on iOS
  static bool get isIOS {
    try {
      return !kIsWeb && Platform.isIOS;
    } catch (e) {
      return false;
    }
  }

  /// Check if running on desktop (Windows, macOS, Linux)
  static bool get isDesktop => !kIsWeb && (isWindows || isMacOS || isLinux);

  /// Check if running on Windows
  static bool get isWindows {
    try {
      return !kIsWeb && Platform.isWindows;
    } catch (e) {
      return false;
    }
  }

  /// Check if running on macOS
  static bool get isMacOS {
    try {
      return !kIsWeb && Platform.isMacOS;
    } catch (e) {
      return false;
    }
  }

  /// Check if running on Linux
  static bool get isLinux {
    try {
      return !kIsWeb && Platform.isLinux;
    } catch (e) {
      return false;
    }
  }

  /// Get platform name
  static String get platformName {
    if (kIsWeb) return 'Web';
    try {
      if (Platform.isAndroid) return 'Android';
      if (Platform.isIOS) return 'iOS';
      if (Platform.isWindows) return 'Windows';
      if (Platform.isMacOS) return 'macOS';
      if (Platform.isLinux) return 'Linux';
    } catch (e) {
      // Platform not available
    }
    return 'Unknown';
  }
}
