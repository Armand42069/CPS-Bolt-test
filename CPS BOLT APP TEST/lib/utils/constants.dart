import 'package:flutter/material.dart';

/// Application-wide constants
class AppConstants {
  // Company Information
  static const String companyName = 'Canyon Protection Services';
  static const String companyShortName = 'CPS';
  static const String companyLocation = 'Johannesburg, South Africa';
  static const String companyPhone = '+27 11 123 4567';
  static const String companyEmail = 'info@cprotections.co.za';
  static const String companyWebsite = 'www.cprotections.co.za';
  static const String adminEmail = 'jjb@cprotections.co.za';

  // Business Hours
  static const String businessHours = 'Mon-Fri: 8:00 AM - 5:00 PM';
  static const String businessHoursSaturday = 'Sat: 9:00 AM - 1:00 PM';
  static const String businessHoursSunday = 'Sun: Closed';

  // Theme Colors
  static const Color primaryColor = Color(0xFFFF6B35);
  static const Color orangeColor = Color(0xFFFF6B35);
  static const Color darkOrangeColor = Color(0xFFE85D2C);
  static const Color lightOrangeColor = Color(0xFFFF8C5F);
  static const Color accentColor = Color(0xFF004E89);
  static const Color backgroundColor = Color(0xFF1A1A1A);
  static const Color surfaceColor = Color(0xFF2D2D2D);
  static const Color errorColor = Color(0xFFCF6679);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFFC107);
  static const Color infoColor = Color(0xFF2196F3);

  // Text Colors
  static const Color textPrimaryColor = Color(0xFFFFFFFF);
  static const Color textSecondaryColor = Color(0xFFB0B0B0);
  static const Color textDisabledColor = Color(0xFF757575);

  // System Constants
  static const String currencySymbol = 'R';
  static const String currencyCode = 'ZAR';
  static const double defaultVatRate = 0.15; // 15% VAT
  static const int defaultDecimalPlaces = 2;

  // Security Settings
  static const int minPinLength = 4;
  static const int maxPinLength = 6;
  static const int sessionTimeoutMinutes = 30;
  static const int maxLoginAttempts = 5;
  static const int lockoutDurationMinutes = 15;

  // Asset Paths
  static const String logoPath = 'assets/images/logo.png';
  static const String logoWhitePath = 'assets/images/logo_white.png';
  static const String placeholderImagePath = 'assets/images/placeholder.png';
  static const String iconPath = 'assets/icons/';

  // Application Settings
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';
  static const String appName = 'CPS Smart Central';
  static const String appTagline = 'Quote & Invoice Management';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // File Upload
  static const int maxFileSize = 10 * 1024 * 1024; // 10 MB
  static const int maxImageSize = 5 * 1024 * 1024; // 5 MB
  static const List<String> allowedImageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
  static const List<String> allowedDocumentExtensions = ['pdf', 'doc', 'docx', 'xls', 'xlsx'];

  // Cache Settings
  static const int cacheExpiryHours = 24;
  static const int maxCacheSize = 50 * 1024 * 1024; // 50 MB

  // API Settings
  static const int apiTimeoutSeconds = 30;
  static const int apiRetryAttempts = 3;
  static const int apiRetryDelaySeconds = 2;

  // Date Formats
  static const String dateFormat = 'yyyy-MM-dd';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';
  static const String displayDateFormat = 'dd MMM yyyy';
  static const String displayDateTimeFormat = 'dd MMM yyyy HH:mm';

  // Document Settings
  static const String quotePrefix = 'QT';
  static const String invoicePrefix = 'INV';
  static const int documentNumberLength = 6;

  // Validation
  static const int minClientNameLength = 2;
  static const int maxClientNameLength = 100;
  static const int minProductNameLength = 2;
  static const int maxProductNameLength = 200;
  static const int maxDescriptionLength = 1000;

  // Email Domain Restrictions
  static const List<String> allowedEmailDomains = [
    'cprotections.co.za',
    'cameraps.co.za',
  ];

  // Roles
  static const String roleAdmin = 'admin';
  static const String roleManager = 'manager';
  static const String roleUser = 'user';

  // Permissions
  static const String permissionViewQuotes = 'view_quotes';
  static const String permissionCreateQuotes = 'create_quotes';
  static const String permissionEditQuotes = 'edit_quotes';
  static const String permissionDeleteQuotes = 'delete_quotes';
  static const String permissionViewClients = 'view_clients';
  static const String permissionCreateClients = 'create_clients';
  static const String permissionEditClients = 'edit_clients';
  static const String permissionDeleteClients = 'delete_clients';
  static const String permissionViewProducts = 'view_products';
  static const String permissionCreateProducts = 'create_products';
  static const String permissionEditProducts = 'edit_products';
  static const String permissionDeleteProducts = 'delete_products';
  static const String permissionViewReports = 'view_reports';
  static const String permissionManageUsers = 'manage_users';
  static const String permissionManageSettings = 'manage_settings';

  // Storage Keys
  static const String storageKeyUser = 'current_user';
  static const String storageKeyToken = 'auth_token';
  static const String storageKeyTheme = 'theme_mode';
  static const String storageKeyLanguage = 'language';
  static const String storageKeyLastSync = 'last_sync';

  // Notification Types
  static const String notificationTypeInfo = 'info';
  static const String notificationTypeSuccess = 'success';
  static const String notificationTypeWarning = 'warning';
  static const String notificationTypeError = 'error';

  // Status Values
  static const String statusDraft = 'draft';
  static const String statusPending = 'pending';
  static const String statusApproved = 'approved';
  static const String statusRejected = 'rejected';
  static const String statusActive = 'active';
  static const String statusInactive = 'inactive';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';

  // Sync Settings
  static const int syncIntervalMinutes = 15;
  static const int maxSyncRetries = 3;

  // UI Settings
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 8.0;
  static const double defaultElevation = 2.0;
  static const double defaultIconSize = 24.0;
  static const double largeIconSize = 32.0;
  static const double smallIconSize = 16.0;

  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);

  // Breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  // Grid Settings
  static const int mobileGridColumns = 1;
  static const int tabletGridColumns = 2;
  static const int desktopGridColumns = 3;
  static const int largeDesktopGridColumns = 4;
}
