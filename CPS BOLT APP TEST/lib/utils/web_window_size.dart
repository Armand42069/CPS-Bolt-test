import 'dart:html' as html;
import 'package:flutter/foundation.dart';

/// Web window size management utilities
class WebWindowSize {
  /// Register web window size utilities
  static void register() {
    if (kIsWeb) {
      debugPrint('Web Window Size utilities registered');
    }
  }

  /// Set window title
  static void setWindowTitle(String title) {
    if (!kIsWeb) return;
    
    try {
      html.document.title = title;
    } catch (e) {
      debugPrint('Error setting window title: $e');
    }
  }

  /// Get window title
  static String getWindowTitle() {
    if (!kIsWeb) return '';
    
    try {
      return html.document.title ?? '';
    } catch (e) {
      debugPrint('Error getting window title: $e');
      return '';
    }
  }

  /// Set window size
  static void setWindowSize(int width, int height) {
    if (!kIsWeb) return;
    
    try {
      html.window.resizeTo(width, height);
    } catch (e) {
      debugPrint('Error setting window size: $e');
    }
  }

  /// Get window width
  static int getWindowWidth() {
    if (!kIsWeb) return 0;
    
    try {
      return html.window.innerWidth ?? 0;
    } catch (e) {
      debugPrint('Error getting window width: $e');
      return 0;
    }
  }

  /// Get window height
  static int getWindowHeight() {
    if (!kIsWeb) return 0;
    
    try {
      return html.window.innerHeight ?? 0;
    } catch (e) {
      debugPrint('Error getting window height: $e');
      return 0;
    }
  }

  /// Get screen width
  static int getScreenWidth() {
    if (!kIsWeb) return 0;
    
    try {
      return html.window.screen?.width ?? 0;
    } catch (e) {
      debugPrint('Error getting screen width: $e');
      return 0;
    }
  }

  /// Get screen height
  static int getScreenHeight() {
    if (!kIsWeb) return 0;
    
    try {
      return html.window.screen?.height ?? 0;
    } catch (e) {
      debugPrint('Error getting screen height: $e');
      return 0;
    }
  }

  /// Set minimum window size
  static void setWindowMinSize(int width, int height) {
    if (!kIsWeb) return;
    
    try {
      // Web doesn't have a direct API for min size
      // This is a placeholder for consistency with desktop
      debugPrint('Min window size set to: ${width}x$height (web limitation)');
    } catch (e) {
      debugPrint('Error setting min window size: $e');
    }
  }

  /// Set maximum window size
  static void setWindowMaxSize(int width, int height) {
    if (!kIsWeb) return;
    
    try {
      // Web doesn't have a direct API for max size
      // This is a placeholder for consistency with desktop
      debugPrint('Max window size set to: ${width}x$height (web limitation)');
    } catch (e) {
      debugPrint('Error setting max window size: $e');
    }
  }

  /// Center window on screen
  static void centerWindow() {
    if (!kIsWeb) return;
    
    try {
      final screenWidth = getScreenWidth();
      final screenHeight = getScreenHeight();
      final windowWidth = getWindowWidth();
      final windowHeight = getWindowHeight();
      
      final left = (screenWidth - windowWidth) ~/ 2;
      final top = (screenHeight - windowHeight) ~/ 2;
      
      html.window.moveTo(left, top);
    } catch (e) {
      debugPrint('Error centering window: $e');
    }
  }

  /// Maximize window
  static void maximizeWindow() {
    if (!kIsWeb) return;
    
    try {
      final screenWidth = getScreenWidth();
      final screenHeight = getScreenHeight();
      setWindowSize(screenWidth, screenHeight);
      html.window.moveTo(0, 0);
    } catch (e) {
      debugPrint('Error maximizing window: $e');
    }
  }

  /// Minimize window (not supported in web)
  static void minimizeWindow() {
    if (!kIsWeb) return;
    debugPrint('Window minimize not supported in web browsers');
  }

  /// Request fullscreen
  static void requestFullscreen() {
    if (!kIsWeb) return;
    
    try {
      html.document.documentElement?.requestFullscreen();
    } catch (e) {
      debugPrint('Error requesting fullscreen: $e');
    }
  }

  /// Exit fullscreen
  static void exitFullscreen() {
    if (!kIsWeb) return;
    
    try {
      html.document.exitFullscreen();
    } catch (e) {
      debugPrint('Error exiting fullscreen: $e');
    }
  }

  /// Check if fullscreen
  static bool isFullscreen() {
    if (!kIsWeb) return false;
    
    try {
      return html.document.fullscreenElement != null;
    } catch (e) {
      debugPrint('Error checking fullscreen: $e');
      return false;
    }
  }

  /// Toggle fullscreen
  static void toggleFullscreen() {
    if (isFullscreen()) {
      exitFullscreen();
    } else {
      requestFullscreen();
    }
  }

  /// Get window position X
  static int getWindowX() {
    if (!kIsWeb) return 0;
    
    try {
      return html.window.screenX ?? 0;
    } catch (e) {
      debugPrint('Error getting window X: $e');
      return 0;
    }
  }

  /// Get window position Y
  static int getWindowY() {
    if (!kIsWeb) return 0;
    
    try {
      return html.window.screenY ?? 0;
    } catch (e) {
      debugPrint('Error getting window Y: $e');
      return 0;
    }
  }

  /// Move window to position
  static void moveWindowTo(int x, int y) {
    if (!kIsWeb) return;
    
    try {
      html.window.moveTo(x, y);
    } catch (e) {
      debugPrint('Error moving window: $e');
    }
  }

  /// Get device pixel ratio
  static double getDevicePixelRatio() {
    if (!kIsWeb) return 1.0;
    
    try {
      return html.window.devicePixelRatio ?? 1.0;
    } catch (e) {
      debugPrint('Error getting device pixel ratio: $e');
      return 1.0;
    }
  }

  /// Check if window is focused
  static bool isWindowFocused() {
    if (!kIsWeb) return false;
    
    try {
      return html.document.hasFocus();
    } catch (e) {
      debugPrint('Error checking window focus: $e');
      return false;
    }
  }

  /// Focus window
  static void focusWindow() {
    if (!kIsWeb) return;
    
    try {
      html.window.focus();
    } catch (e) {
      debugPrint('Error focusing window: $e');
    }
  }

  /// Blur window
  static void blurWindow() {
    if (!kIsWeb) return;
    
    try {
      html.window.blur();
    } catch (e) {
      debugPrint('Error blurring window: $e');
    }
  }

  /// Add window resize listener
  static void addResizeListener(void Function(html.Event) callback) {
    if (!kIsWeb) return;
    
    try {
      html.window.addEventListener('resize', callback);
    } catch (e) {
      debugPrint('Error adding resize listener: $e');
    }
  }

  /// Remove window resize listener
  static void removeResizeListener(void Function(html.Event) callback) {
    if (!kIsWeb) return;
    
    try {
      html.window.removeEventListener('resize', callback);
    } catch (e) {
      debugPrint('Error removing resize listener: $e');
    }
  }

  /// Add window focus listener
  static void addFocusListener(void Function(html.Event) callback) {
    if (!kIsWeb) return;
    
    try {
      html.window.addEventListener('focus', callback);
    } catch (e) {
      debugPrint('Error adding focus listener: $e');
    }
  }

  /// Remove window focus listener
  static void removeFocusListener(void Function(html.Event) callback) {
    if (!kIsWeb) return;
    
    try {
      html.window.removeEventListener('focus', callback);
    } catch (e) {
      debugPrint('Error removing focus listener: $e');
    }
  }

  /// Add window blur listener
  static void addBlurListener(void Function(html.Event) callback) {
    if (!kIsWeb) return;
    
    try {
      html.window.addEventListener('blur', callback);
    } catch (e) {
      debugPrint('Error adding blur listener: $e');
    }
  }

  /// Remove window blur listener
  static void removeBlurListener(void Function(html.Event) callback) {
    if (!kIsWeb) return;
    
    try {
      html.window.removeEventListener('blur', callback);
    } catch (e) {
      debugPrint('Error removing blur listener: $e');
    }
  }

  /// Get viewport size
  static Map<String, int> getViewportSize() {
    return {
      'width': getWindowWidth(),
      'height': getWindowHeight(),
    };
  }

  /// Get screen size
  static Map<String, int> getScreenSize() {
    return {
      'width': getScreenWidth(),
      'height': getScreenHeight(),
    };
  }

  /// Get window info
  static Map<String, dynamic> getWindowInfo() {
    return {
      'title': getWindowTitle(),
      'width': getWindowWidth(),
      'height': getWindowHeight(),
      'x': getWindowX(),
      'y': getWindowY(),
      'screenWidth': getScreenWidth(),
      'screenHeight': getScreenHeight(),
      'devicePixelRatio': getDevicePixelRatio(),
      'isFullscreen': isFullscreen(),
      'isFocused': isWindowFocused(),
    };
  }
}

/// Registry for web window size utilities
class WebWindowSizeRegistry {
  static bool _registered = false;

  /// Register web window size utilities
  static void register() {
    if (_registered) return;
    
    if (kIsWeb) {
      WebWindowSize.register();
      _registered = true;
    }
  }
}
