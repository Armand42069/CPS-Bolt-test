import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';

/// Service for managing in-app notifications
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final List<AppNotification> _notifications = [];
  final List<Function(List<AppNotification>)> _listeners = [];

  /// Get all notifications
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  /// Get unread count
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  /// Add a listener
  void addListener(Function(List<AppNotification>) listener) {
    _listeners.add(listener);
  }

  /// Remove a listener
  void removeListener(Function(List<AppNotification>) listener) {
    _listeners.remove(listener);
  }

  /// Notify all listeners
  void _notifyListeners() {
    for (final listener in _listeners) {
      listener(_notifications);
    }
  }

  /// Add a notification
  void addNotification({
    required String title,
    required String message,
    NotificationType type = NotificationType.info,
    Map<String, dynamic>? data,
  }) {
    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      type: type,
      timestamp: DateTime.now(),
      isRead: false,
      data: data,
    );

    _notifications.insert(0, notification);
    _notifyListeners();

    Logger.info('Notification added: $title');
  }

  /// Mark notification as read
  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      _notifyListeners();
      Logger.debug('Notification marked as read: $notificationId');
    }
  }

  /// Mark all as read
  void markAllAsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    _notifyListeners();
    Logger.debug('All notifications marked as read');
  }

  /// Remove a notification
  void removeNotification(String notificationId) {
    _notifications.removeWhere((n) => n.id == notificationId);
    _notifyListeners();
    Logger.debug('Notification removed: $notificationId');
  }

  /// Clear all notifications
  void clearAll() {
    _notifications.clear();
    _notifyListeners();
    Logger.debug('All notifications cleared');
  }

  /// Show snackbar notification
  void showSnackBar(
    BuildContext context, {
    required String message,
    NotificationType type = NotificationType.info,
    Duration duration = const Duration(seconds: 4),
    SnackBarAction? action,
  }) {
    final color = _getColorForType(type);
    final icon = _getIconForType(type);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        duration: duration,
        action: action,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  /// Show success message
  void showSuccess(BuildContext context, String message) {
    showSnackBar(
      context,
      message: message,
      type: NotificationType.success,
    );
  }

  /// Show error message
  void showError(BuildContext context, String message) {
    showSnackBar(
      context,
      message: message,
      type: NotificationType.error,
    );
  }

  /// Show warning message
  void showWarning(BuildContext context, String message) {
    showSnackBar(
      context,
      message: message,
      type: NotificationType.warning,
    );
  }

  /// Show info message
  void showInfo(BuildContext context, String message) {
    showSnackBar(
      context,
      message: message,
      type: NotificationType.info,
    );
  }

  /// Get color for notification type
  Color _getColorForType(NotificationType type) {
    switch (type) {
      case NotificationType.success:
        return AppConstants.successColor;
      case NotificationType.error:
        return AppConstants.errorColor;
      case NotificationType.warning:
        return AppConstants.warningColor;
      case NotificationType.info:
        return AppConstants.infoColor;
    }
  }

  /// Get icon for notification type
  IconData _getIconForType(NotificationType type) {
    switch (type) {
      case NotificationType.success:
        return Icons.check_circle;
      case NotificationType.error:
        return Icons.error;
      case NotificationType.warning:
        return Icons.warning;
      case NotificationType.info:
        return Icons.info;
    }
  }
}

/// Notification type enum
enum NotificationType {
  info,
  success,
  warning,
  error,
}

/// Notification model
class AppNotification {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final Map<String, dynamic>? data;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    required this.isRead,
    this.data,
  });

  AppNotification copyWith({
    String? id,
    String? title,
    String? message,
    NotificationType? type,
    DateTime? timestamp,
    bool? isRead,
    Map<String, dynamic>? data,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      data: data ?? this.data,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'type': type.toString(),
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'data': data,
    };
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      title: json['title'],
      message: json['message'],
      type: NotificationType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => NotificationType.info,
      ),
      timestamp: DateTime.parse(json['timestamp']),
      isRead: json['isRead'] ?? false,
      data: json['data'],
    );
  }
}
