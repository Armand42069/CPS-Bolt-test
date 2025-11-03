import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../utils/logger.dart';
import '../utils/constants.dart';

/// Service for managing user sessions
class SessionService {
  static const String _keyCurrentUser = 'current_user_session';
  static const String _keySessionStart = 'session_start_time';
  static const String _keyLastActivity = 'last_activity_time';
  static const String _keySessionToken = 'session_token';

  SharedPreferences? _prefs;

  /// Initialize session service
  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      Logger.info('Session service initialized');
    } catch (e) {
      Logger.error('Failed to initialize session service: $e');
    }
  }

  /// Start a new session
  Future<void> startSession(UserModel user, String token) async {
    await _ensureInitialized();

    try {
      Logger.info('Starting session for user: ${user.email}');

      final now = DateTime.now().toIso8601String();
      
      await _prefs?.setString(_keyCurrentUser, user.toJson().toString());
      await _prefs?.setString(_keySessionStart, now);
      await _prefs?.setString(_keyLastActivity, now);
      await _prefs?.setString(_keySessionToken, token);

      Logger.info('Session started successfully');
    } catch (e) {
      Logger.error('Error starting session: $e');
      rethrow;
    }
  }

  /// End current session
  Future<void> endSession() async {
    await _ensureInitialized();

    try {
      Logger.info('Ending session');

      await _prefs?.remove(_keyCurrentUser);
      await _prefs?.remove(_keySessionStart);
      await _prefs?.remove(_keyLastActivity);
      await _prefs?.remove(_keySessionToken);

      Logger.info('Session ended');
    } catch (e) {
      Logger.error('Error ending session: $e');
    }
  }

  /// Update last activity time
  Future<void> updateActivity() async {
    await _ensureInitialized();

    try {
      await _prefs?.setString(_keyLastActivity, DateTime.now().toIso8601String());
      Logger.debug('Activity updated');
    } catch (e) {
      Logger.error('Error updating activity: $e');
    }
  }

  /// Check if session exists
  Future<bool> hasActiveSession() async {
    await _ensureInitialized();
    return _prefs?.containsKey(_keyCurrentUser) ?? false;
  }

  /// Get session token
  Future<String?> getSessionToken() async {
    await _ensureInitialized();
    return _prefs?.getString(_keySessionToken);
  }

  /// Get session start time
  Future<DateTime?> getSessionStartTime() async {
    await _ensureInitialized();
    
    final timeString = _prefs?.getString(_keySessionStart);
    if (timeString == null) return null;

    try {
      return DateTime.parse(timeString);
    } catch (e) {
      Logger.error('Error parsing session start time: $e');
      return null;
    }
  }

  /// Get last activity time
  Future<DateTime?> getLastActivityTime() async {
    await _ensureInitialized();
    
    final timeString = _prefs?.getString(_keyLastActivity);
    if (timeString == null) return null;

    try {
      return DateTime.parse(timeString);
    } catch (e) {
      Logger.error('Error parsing last activity time: $e');
      return null;
    }
  }

  /// Get session duration
  Future<Duration?> getSessionDuration() async {
    final startTime = await getSessionStartTime();
    if (startTime == null) return null;

    return DateTime.now().difference(startTime);
  }

  /// Check if session is expired
  Future<bool> isSessionExpired() async {
    final lastActivity = await getLastActivityTime();
    if (lastActivity == null) return true;

    final now = DateTime.now();
    final difference = now.difference(lastActivity);
    final timeout = Duration(minutes: AppConstants.sessionTimeoutMinutes);

    return difference > timeout;
  }

  /// Check if session is valid
  Future<bool> isSessionValid() async {
    if (!await hasActiveSession()) return false;
    if (await isSessionExpired()) {
      await endSession();
      return false;
    }
    return true;
  }

  /// Refresh session
  Future<void> refreshSession() async {
    await updateActivity();
    Logger.debug('Session refreshed');
  }

  /// Get session info
  Future<Map<String, dynamic>> getSessionInfo() async {
    await _ensureInitialized();

    return {
      'has_active_session': await hasActiveSession(),
      'session_start': await getSessionStartTime(),
      'last_activity': await getLastActivityTime(),
      'session_duration': await getSessionDuration(),
      'is_expired': await isSessionExpired(),
      'is_valid': await isSessionValid(),
    };
  }

  /// Extend session timeout
  Future<void> extendSession() async {
    await updateActivity();
    Logger.info('Session extended');
  }

  /// Get time until session expires
  Future<Duration?> getTimeUntilExpiry() async {
    final lastActivity = await getLastActivityTime();
    if (lastActivity == null) return null;

    final timeout = Duration(minutes: AppConstants.sessionTimeoutMinutes);
    final expiryTime = lastActivity.add(timeout);
    final now = DateTime.now();

    if (now.isAfter(expiryTime)) return Duration.zero;

    return expiryTime.difference(now);
  }

  /// Check if session will expire soon
  Future<bool> willExpireSoon({Duration threshold = const Duration(minutes: 5)}) async {
    final timeUntilExpiry = await getTimeUntilExpiry();
    if (timeUntilExpiry == null) return false;

    return timeUntilExpiry <= threshold;
  }

  /// Get session statistics
  Future<Map<String, dynamic>> getSessionStatistics() async {
    final duration = await getSessionDuration();
    final timeUntilExpiry = await getTimeUntilExpiry();

    return {
      'session_duration_minutes': duration?.inMinutes ?? 0,
      'time_until_expiry_minutes': timeUntilExpiry?.inMinutes ?? 0,
      'is_expired': await isSessionExpired(),
      'will_expire_soon': await willExpireSoon(),
    };
  }

  /// Clear all session data
  Future<void> clearAllSessions() async {
    await endSession();
    Logger.info('All sessions cleared');
  }

  /// Ensure service is initialized
  Future<void> _ensureInitialized() async {
    if (_prefs == null) {
      await initialize();
    }
  }
}
