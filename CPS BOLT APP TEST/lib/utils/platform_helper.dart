import 'package:flutter/foundation.dart' show kIsWeb;

/// Platform detection and helper utilities
class PlatformHelper {
  /// Check if running on web
  static bool get isWeb => kIsWeb;

  /// Check if running on mobile (Android or iOS)
  static bool get isMobile => !kIsWeb && (isAndroid || isIOS);

  /// Check if running on desktop (Windows, macOS, or Linux)
  static bool get isDesktop => !kIsWeb && (isWindows || isMacOS || isLinux);

  /// Check if running on Android
  static bool get isAndroid {
    if (kIsWeb) return false;
    try {
      return defaultTargetPlatform == TargetPlatform.android;
    } catch (e) {
      return false;
    }
  }

  /// Check if running on iOS
  static bool get isIOS {
    if (kIsWeb) return false;
    try {
      return defaultTargetPlatform == TargetPlatform.iOS;
    } catch (e) {
      return false;
    }
  }

  /// Check if running on Windows
  static bool get isWindows {
    if (kIsWeb) return false;
    try {
      return defaultTargetPlatform == TargetPlatform.windows;
    } catch (e) {
      return false;
    }
  }

  /// Check if running on macOS
  static bool get isMacOS {
    if (kIsWeb) return false;
    try {
      return defaultTargetPlatform == TargetPlatform.macOS;
    } catch (e) {
      return false;
    }
  }

  /// Check if running on Linux
  static bool get isLinux {
    if (kIsWeb) return false;
    try {
      return defaultTargetPlatform == TargetPlatform.linux;
    } catch (e) {
      return false;
    }
  }

  /// Get platform name
  static String get platformName {
    if (isWeb) return 'Web';
    if (isAndroid) return 'Android';
    if (isIOS) return 'iOS';
    if (isWindows) return 'Windows';
    if (isMacOS) return 'macOS';
    if (isLinux) return 'Linux';
    return 'Unknown';
  }

  /// Check if platform supports file system
  static bool get supportsFileSystem => !isWeb;

  /// Check if platform supports native sharing
  static bool get supportsNativeSharing => isMobile;

  /// Check if platform supports window management
  static bool get supportsWindowManagement => isDesktop;

  /// Check if platform supports notifications
  static bool get supportsNotifications => !isWeb;

  /// Check if platform supports background tasks
  static bool get supportsBackgroundTasks => isMobile;

  /// Check if platform supports camera
  static bool get supportsCamera => isMobile;

  /// Check if platform supports biometrics
  static bool get supportsBiometrics => isMobile;

  /// Get default target platform
  static TargetPlatform get defaultTargetPlatform {
    if (kIsWeb) throw UnsupportedError('Platform not available on web');
    // This will be overridden by platform-specific implementations
    return TargetPlatform.android;
  }
}

/// Target platforms
enum TargetPlatform {
  android,
  iOS,
  windows,
  macOS,
  linux,
}
