import 'package:flutter/foundation.dart';

/// Logging utility for the application
class Logger {
  static const String _prefix = '[CPS]';
  static bool _enabled = true;
  static LogLevel _minLevel = LogLevel.debug;

  /// Enable or disable logging
  static void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  /// Set minimum log level
  static void setMinLevel(LogLevel level) {
    _minLevel = level;
  }

  /// Log debug message
  static void debug(String message, [String? tag]) {
    _log(LogLevel.debug, message, tag);
  }

  /// Log info message
  static void info(String message, [String? tag]) {
    _log(LogLevel.info, message, tag);
  }

  /// Log warning message
  static void warning(String message, [String? tag]) {
    _log(LogLevel.warning, message, tag);
  }

  /// Log error message
  static void error(String message, [String? tag]) {
    _log(LogLevel.error, message, tag);
  }

  /// Log critical message
  static void critical(String message, [String? tag]) {
    _log(LogLevel.critical, message, tag);
  }

  /// Internal logging method
  static void _log(LogLevel level, String message, String? tag) {
    if (!_enabled || level.index < _minLevel.index) {
      return;
    }

    final timestamp = DateTime.now().toIso8601String();
    final tagStr = tag != null ? '[$tag]' : '';
    final levelStr = level.name.toUpperCase();
    final logMessage = '$_prefix $timestamp [$levelStr] $tagStr $message';

    if (kDebugMode) {
      switch (level) {
        case LogLevel.debug:
          debugPrint('🔍 $logMessage');
          break;
        case LogLevel.info:
          debugPrint('ℹ️ $logMessage');
          break;
        case LogLevel.warning:
          debugPrint('⚠️ $logMessage');
          break;
        case LogLevel.error:
          debugPrint('❌ $logMessage');
          break;
        case LogLevel.critical:
          debugPrint('🔥 $logMessage');
          break;
      }
    }

    // In production, you might want to send logs to a service
    // _sendToLoggingService(level, message, tag);
  }

  /// Log with custom data
  static void logWithData(
    LogLevel level,
    String message,
    Map<String, dynamic> data, [
    String? tag,
  ]) {
    final dataStr = data.entries
        .map((e) => '${e.key}: ${e.value}')
        .join(', ');
    _log(level, '$message | Data: {$dataStr}', tag);
  }

  /// Log API request
  static void apiRequest(String method, String endpoint, [Map<String, dynamic>? params]) {
    final paramsStr = params != null ? ' | Params: $params' : '';
    info('API Request: $method $endpoint$paramsStr', 'API');
  }

  /// Log API response
  static void apiResponse(String endpoint, int statusCode, [dynamic data]) {
    final dataStr = data != null ? ' | Data: $data' : '';
    info('API Response: $endpoint | Status: $statusCode$dataStr', 'API');
  }

  /// Log API error
  static void apiError(String endpoint, dynamic error) {
    error('API Error: $endpoint | Error: $error', 'API');
  }

  /// Log database operation
  static void dbOperation(String operation, String table, [Map<String, dynamic>? data]) {
    final dataStr = data != null ? ' | Data: $data' : '';
    debug('DB Operation: $operation on $table$dataStr', 'DB');
  }

  /// Log navigation
  static void navigation(String from, String to) {
    debug('Navigation: $from -> $to', 'NAV');
  }

  /// Log user action
  static void userAction(String action, [Map<String, dynamic>? context]) {
    final contextStr = context != null ? ' | Context: $context' : '';
    info('User Action: $action$contextStr', 'USER');
  }

  /// Log performance metric
  static void performance(String operation, Duration duration) {
    info('Performance: $operation took ${duration.inMilliseconds}ms', 'PERF');
  }

  /// Log authentication event
  static void auth(String event, [String? userId]) {
    final userStr = userId != null ? ' | User: $userId' : '';
    info('Auth: $event$userStr', 'AUTH');
  }

  /// Log cache operation
  static void cache(String operation, String key, [bool hit = false]) {
    final hitStr = hit ? ' (HIT)' : ' (MISS)';
    debug('Cache: $operation $key$hitStr', 'CACHE');
  }

  /// Log sync operation
  static void sync(String operation, [int? itemCount]) {
    final countStr = itemCount != null ? ' | Items: $itemCount' : '';
    info('Sync: $operation$countStr', 'SYNC');
  }

  /// Start a timer for performance tracking
  static Stopwatch startTimer(String operation) {
    debug('Starting timer: $operation', 'TIMER');
    return Stopwatch()..start();
  }

  /// Stop a timer and log the duration
  static void stopTimer(Stopwatch stopwatch, String operation) {
    stopwatch.stop();
    performance(operation, stopwatch.elapsed);
  }

  /// Log section separator
  static void separator([String? label]) {
    if (!_enabled) return;
    final line = '=' * 80;
    if (label != null) {
      debug('$line\n  $label\n$line');
    } else {
      debug(line);
    }
  }
}

/// Log levels
enum LogLevel {
  debug,
  info,
  warning,
  error,
  critical,
}

/// Extension for easier logging
extension LoggerExtension on Object {
  void logDebug([String? tag]) {
    Logger.debug(toString(), tag);
  }

  void logInfo([String? tag]) {
    Logger.info(toString(), tag);
  }

  void logWarning([String? tag]) {
    Logger.warning(toString(), tag);
  }

  void logError([String? tag]) {
    Logger.error(toString(), tag);
  }
}
