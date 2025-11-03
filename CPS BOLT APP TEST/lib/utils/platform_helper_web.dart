import 'dart:html' as html;
import 'package:flutter/foundation.dart';

/// Web platform helper implementation
class PlatformHelperWeb {
  /// Register web platform implementation
  static void register() {
    // This method is called from main_web.dart to register web-specific implementations
    debugPrint('Web Platform Helper registered');
  }

  /// Get the current window
  static html.Window get window => html.window;

  /// Get the document
  static html.Document get document => html.document;

  /// Get the navigator
  static html.Navigator get navigator => html.window.navigator;

  /// Get the location
  static html.Location get location => html.window.location;

  /// Get the history
  static html.History get history => html.window.history;

  /// Get the local storage
  static html.Storage get localStorage => html.window.localStorage;

  /// Get the session storage
  static html.Storage get sessionStorage => html.window.sessionStorage;

  /// Get user agent
  static String get userAgent => navigator.userAgent;

  /// Get platform
  static String get platform => navigator.platform ?? 'Unknown';

  /// Get language
  static String get language => navigator.language;

  /// Get languages
  static List<String> get languages => navigator.languages ?? [];

  /// Check if online
  static bool get isOnline => navigator.onLine ?? true;

  /// Get screen width
  static int get screenWidth => html.window.screen?.width ?? 0;

  /// Get screen height
  static int get screenHeight => html.window.screen?.height ?? 0;

  /// Get window width
  static int get windowWidth => html.window.innerWidth ?? 0;

  /// Get window height
  static int get windowHeight => html.window.innerHeight ?? 0;

  /// Get device pixel ratio
  static double get devicePixelRatio => html.window.devicePixelRatio ?? 1.0;

  /// Check if running on mobile browser
  static bool get isMobileBrowser {
    final ua = userAgent.toLowerCase();
    return ua.contains('mobile') ||
        ua.contains('android') ||
        ua.contains('iphone') ||
        ua.contains('ipad') ||
        ua.contains('ipod');
  }

  /// Check if running on tablet browser
  static bool get isTabletBrowser {
    final ua = userAgent.toLowerCase();
    return ua.contains('tablet') || ua.contains('ipad');
  }

  /// Check if running on desktop browser
  static bool get isDesktopBrowser => !isMobileBrowser && !isTabletBrowser;

  /// Check if running in Chrome
  static bool get isChrome {
    final ua = userAgent.toLowerCase();
    return ua.contains('chrome') && !ua.contains('edge');
  }

  /// Check if running in Firefox
  static bool get isFirefox => userAgent.toLowerCase().contains('firefox');

  /// Check if running in Safari
  static bool get isSafari {
    final ua = userAgent.toLowerCase();
    return ua.contains('safari') && !ua.contains('chrome');
  }

  /// Check if running in Edge
  static bool get isEdge => userAgent.toLowerCase().contains('edge');

  /// Get current URL
  static String get currentUrl => location.href;

  /// Get current path
  static String get currentPath => location.pathname ?? '/';

  /// Get current hash
  static String get currentHash => location.hash;

  /// Get current search params
  static String get currentSearch => location.search ?? '';

  /// Navigate to URL
  static void navigateTo(String url) {
    location.href = url;
  }

  /// Reload page
  static void reload() {
    location.reload();
  }

  /// Go back in history
  static void goBack() {
    history.back();
  }

  /// Go forward in history
  static void goForward() {
    history.forward();
  }

  /// Push state to history
  static void pushState(dynamic data, String title, String url) {
    history.pushState(data, title, url);
  }

  /// Replace state in history
  static void replaceState(dynamic data, String title, String url) {
    history.replaceState(data, title, url);
  }

  /// Set page title
  static void setTitle(String title) {
    document.title = title;
  }

  /// Get page title
  static String get title => document.title ?? '';

  /// Set local storage item
  static void setLocalStorage(String key, String value) {
    localStorage[key] = value;
  }

  /// Get local storage item
  static String? getLocalStorage(String key) {
    return localStorage[key];
  }

  /// Remove local storage item
  static void removeLocalStorage(String key) {
    localStorage.remove(key);
  }

  /// Clear local storage
  static void clearLocalStorage() {
    localStorage.clear();
  }

  /// Set session storage item
  static void setSessionStorage(String key, String value) {
    sessionStorage[key] = value;
  }

  /// Get session storage item
  static String? getSessionStorage(String key) {
    return sessionStorage[key];
  }

  /// Remove session storage item
  static void removeSessionStorage(String key) {
    sessionStorage.remove(key);
  }

  /// Clear session storage
  static void clearSessionStorage() {
    sessionStorage.clear();
  }

  /// Download file
  static void downloadFile(List<int> bytes, String filename, String mimeType) {
    final blob = html.Blob([bytes], mimeType);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', filename)
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  /// Open in new tab
  static void openInNewTab(String url) {
    html.window.open(url, '_blank');
  }

  /// Copy to clipboard
  static Future<void> copyToClipboard(String text) async {
    await html.window.navigator.clipboard?.writeText(text);
  }

  /// Read from clipboard
  static Future<String?> readFromClipboard() async {
    return await html.window.navigator.clipboard?.readText();
  }

  /// Show alert
  static void showAlert(String message) {
    html.window.alert(message);
  }

  /// Show confirm dialog
  static bool showConfirm(String message) {
    return html.window.confirm(message);
  }

  /// Show prompt dialog
  static String? showPrompt(String message, [String? defaultValue]) {
    return html.window.prompt(message, defaultValue ?? '');
  }

  /// Print page
  static void print() {
    html.window.print();
  }

  /// Get cookie
  static String? getCookie(String name) {
    final cookies = document.cookie?.split(';') ?? [];
    for (final cookie in cookies) {
      final parts = cookie.trim().split('=');
      if (parts.length == 2 && parts[0] == name) {
        return parts[1];
      }
    }
    return null;
  }

  /// Set cookie
  static void setCookie(String name, String value, {int? maxAge, String? path}) {
    var cookie = '$name=$value';
    if (maxAge != null) {
      cookie += '; max-age=$maxAge';
    }
    if (path != null) {
      cookie += '; path=$path';
    }
    document.cookie = cookie;
  }

  /// Delete cookie
  static void deleteCookie(String name) {
    document.cookie = '$name=; max-age=0';
  }

  /// Add event listener to window
  static void addEventListener(String event, Function(html.Event) callback) {
    html.window.addEventListener(event, callback);
  }

  /// Remove event listener from window
  static void removeEventListener(String event, Function(html.Event) callback) {
    html.window.removeEventListener(event, callback);
  }

  /// Request fullscreen
  static void requestFullscreen() {
    document.documentElement?.requestFullscreen();
  }

  /// Exit fullscreen
  static void exitFullscreen() {
    document.exitFullscreen();
  }

  /// Check if fullscreen
  static bool get isFullscreen => document.fullscreenElement != null;

  /// Get query parameter
  static String? getQueryParameter(String name) {
    final uri = Uri.parse(currentUrl);
    return uri.queryParameters[name];
  }

  /// Get all query parameters
  static Map<String, String> get queryParameters {
    final uri = Uri.parse(currentUrl);
    return uri.queryParameters;
  }

  /// Check if running in iframe
  static bool get isInIframe => html.window.self != html.window.top;

  /// Get referrer
  static String get referrer => document.referrer ?? '';

  /// Focus window
  static void focus() {
    html.window.focus();
  }

  /// Blur window
  static void blur() {
    html.window.blur();
  }

  /// Scroll to top
  static void scrollToTop() {
    html.window.scrollTo(0, 0);
  }

  /// Scroll to position
  static void scrollTo(int x, int y) {
    html.window.scrollTo(x, y);
  }

  /// Get scroll position
  static int get scrollX => html.window.scrollX ?? 0;
  static int get scrollY => html.window.scrollY ?? 0;
}
