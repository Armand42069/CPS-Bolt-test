import 'package:intl/intl.dart';
import 'constants.dart';

/// General helper functions
class Helpers {
  /// Format currency
  static String formatCurrency(double amount, {bool includeSymbol = true}) {
    final formatter = NumberFormat.currency(
      symbol: includeSymbol ? AppConstants.currencySymbol : '',
      decimalDigits: AppConstants.defaultDecimalPlaces,
    );
    return formatter.format(amount);
  }

  /// Format date
  static String formatDate(DateTime date, {String? format}) {
    final formatter = DateFormat(format ?? AppConstants.displayDateFormat);
    return formatter.format(date);
  }

  /// Format date time
  static String formatDateTime(DateTime dateTime, {String? format}) {
    final formatter = DateFormat(format ?? AppConstants.displayDateTimeFormat);
    return formatter.format(dateTime);
  }

  /// Parse date string
  static DateTime? parseDate(String dateString) {
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  /// Format phone number
  static String formatPhoneNumber(String phone) {
    // Remove all non-digit characters
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    
    if (digits.length == 10) {
      // Format as (012) 345-6789
      return '(${digits.substring(0, 3)}) ${digits.substring(3, 6)}-${digits.substring(6)}';
    } else if (digits.length == 11 && digits.startsWith('27')) {
      // Format as +27 12 345 6789
      return '+${digits.substring(0, 2)} ${digits.substring(2, 4)} ${digits.substring(4, 7)} ${digits.substring(7)}';
    }
    
    return phone;
  }

  /// Format percentage
  static String formatPercentage(double value, {int decimals = 2}) {
    return '${value.toStringAsFixed(decimals)}%';
  }

  /// Calculate VAT amount
  static double calculateVAT(double amount, {double? vatRate}) {
    final rate = vatRate ?? AppConstants.defaultVatRate;
    return amount * rate;
  }

  /// Calculate total with VAT
  static double calculateTotalWithVAT(double amount, {double? vatRate}) {
    return amount + calculateVAT(amount, vatRate: vatRate);
  }

  /// Calculate discount amount
  static double calculateDiscount(double amount, double discountPercentage) {
    return amount * (discountPercentage / 100);
  }

  /// Calculate amount after discount
  static double calculateAfterDiscount(double amount, double discountPercentage) {
    return amount - calculateDiscount(amount, discountPercentage);
  }

  /// Generate document number
  static String generateDocumentNumber(String prefix, int number) {
    final paddedNumber = number.toString().padLeft(
      AppConstants.documentNumberLength,
      '0',
    );
    return '$prefix-$paddedNumber';
  }

  /// Truncate string
  static String truncate(String text, int maxLength, {String suffix = '...'}) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength - suffix.length)}$suffix';
  }

  /// Capitalize first letter
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  /// Capitalize each word
  static String capitalizeWords(String text) {
    return text.split(' ').map((word) => capitalize(word)).join(' ');
  }

  /// Convert to title case
  static String toTitleCase(String text) {
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  /// Get initials from name
  static String getInitials(String name, {int maxInitials = 2}) {
    final words = name.trim().split(RegExp(r'\s+'));
    final initials = words
        .take(maxInitials)
        .map((word) => word.isNotEmpty ? word[0].toUpperCase() : '')
        .join();
    return initials;
  }

  /// Format file size
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  /// Get file extension
  static String getFileExtension(String filename) {
    final lastDot = filename.lastIndexOf('.');
    if (lastDot == -1) return '';
    return filename.substring(lastDot + 1).toLowerCase();
  }

  /// Check if file is image
  static bool isImageFile(String filename) {
    final extension = getFileExtension(filename);
    return AppConstants.allowedImageExtensions.contains(extension);
  }

  /// Check if file is document
  static bool isDocumentFile(String filename) {
    final extension = getFileExtension(filename);
    return AppConstants.allowedDocumentExtensions.contains(extension);
  }

  /// Generate random string
  static String generateRandomString(int length) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    return List.generate(
      length,
      (index) => chars[(random + index) % chars.length],
    ).join();
  }

  /// Debounce function
  static Function debounce(
    Function func, {
    Duration delay = const Duration(milliseconds: 500),
  }) {
    DateTime? lastCall;
    return () {
      final now = DateTime.now();
      if (lastCall == null || now.difference(lastCall!) > delay) {
        lastCall = now;
        func();
      }
    };
  }

  /// Throttle function
  static Function throttle(
    Function func, {
    Duration duration = const Duration(milliseconds: 500),
  }) {
    bool canCall = true;
    return () {
      if (canCall) {
        func();
        canCall = false;
        Future.delayed(duration, () => canCall = true);
      }
    };
  }

  /// Check if string is null or empty
  static bool isNullOrEmpty(String? value) {
    return value == null || value.trim().isEmpty;
  }

  /// Check if list is null or empty
  static bool isListNullOrEmpty(List? list) {
    return list == null || list.isEmpty;
  }

  /// Safe parse int
  static int? parseInt(String? value, {int? defaultValue}) {
    if (value == null) return defaultValue;
    return int.tryParse(value) ?? defaultValue;
  }

  /// Safe parse double
  static double? parseDouble(String? value, {double? defaultValue}) {
    if (value == null) return defaultValue;
    return double.tryParse(value) ?? defaultValue;
  }

  /// Get time ago string
  static String timeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'Just now';
    }
  }

  /// Get relative date string
  static String relativeDate(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final date = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (date == today) {
      return 'Today';
    } else if (date == yesterday) {
      return 'Yesterday';
    } else if (now.difference(dateTime).inDays < 7) {
      return DateFormat('EEEE').format(dateTime);
    } else {
      return formatDate(dateTime);
    }
  }

  /// Round to decimal places
  static double roundToDecimal(double value, int places) {
    final mod = 10.0 * places;
    return (value * mod).round() / mod;
  }

  /// Clamp value between min and max
  static T clamp<T extends num>(T value, T min, T max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }

  /// Check if email domain is allowed
  static bool isAllowedEmailDomain(String email) {
    final domain = email.split('@').last.toLowerCase();
    return AppConstants.allowedEmailDomains.contains(domain);
  }

  /// Get status color
  static String getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'approved':
      case 'completed':
        return 'green';
      case 'pending':
      case 'draft':
        return 'orange';
      case 'inactive':
      case 'rejected':
      case 'cancelled':
        return 'red';
      default:
        return 'grey';
    }
  }

  /// Compare versions
  static int compareVersions(String v1, String v2) {
    final parts1 = v1.split('.').map(int.parse).toList();
    final parts2 = v2.split('.').map(int.parse).toList();
    
    for (int i = 0; i < parts1.length && i < parts2.length; i++) {
      if (parts1[i] > parts2[i]) return 1;
      if (parts1[i] < parts2[i]) return -1;
    }
    
    return parts1.length.compareTo(parts2.length);
  }
}
