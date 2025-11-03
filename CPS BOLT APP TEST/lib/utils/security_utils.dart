import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Security utilities for the application
class SecurityUtils {
  /// Hash a PIN using SHA-256
  static String hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Verify a PIN against a hash
  static bool verifyPin(String pin, String hash) {
    final pinHash = hashPin(pin);
    return pinHash == hash;
  }

  /// Generate a secure token
  static String generateToken([int length = 32]) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = timestamp.toString() + DateTime.now().microsecond.toString();
    final bytes = utf8.encode(random);
    final digest = sha256.convert(bytes);
    return digest.toString().substring(0, length);
  }

  /// Hash a password using SHA-256 with salt
  static String hashPassword(String password, String salt) {
    final saltedPassword = password + salt;
    final bytes = utf8.encode(saltedPassword);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Generate a salt
  static String generateSalt() {
    return generateToken(16);
  }

  /// Verify a password against a hash
  static bool verifyPassword(String password, String hash, String salt) {
    final passwordHash = hashPassword(password, salt);
    return passwordHash == hash;
  }

  /// Sanitize input to prevent injection attacks
  static String sanitizeInput(String input) {
    return input
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#x27;')
        .replaceAll('/', '&#x2F;');
  }

  /// Validate token format
  static bool isValidToken(String token) {
    if (token.isEmpty) return false;
    final tokenRegex = RegExp(r'^[a-f0-9]{32,}$');
    return tokenRegex.hasMatch(token);
  }

  /// Check if PIN is strong enough
  static bool isStrongPin(String pin) {
    if (pin.length < 4) return false;
    
    // Check if PIN is not all same digits
    if (RegExp(r'^(\d)\1+$').hasMatch(pin)) return false;
    
    // Check if PIN is not sequential
    if (_isSequential(pin)) return false;
    
    return true;
  }

  /// Check if digits are sequential
  static bool _isSequential(String pin) {
    for (int i = 0; i < pin.length - 1; i++) {
      final current = int.parse(pin[i]);
      final next = int.parse(pin[i + 1]);
      if ((next - current).abs() != 1) return false;
    }
    return true;
  }

  /// Mask sensitive data
  static String maskData(String data, {int visibleChars = 4}) {
    if (data.length <= visibleChars) return data;
    final visible = data.substring(data.length - visibleChars);
    final masked = '*' * (data.length - visibleChars);
    return masked + visible;
  }

  /// Mask email
  static String maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    
    final username = parts[0];
    final domain = parts[1];
    
    if (username.length <= 2) return email;
    
    final visibleStart = username.substring(0, 2);
    final masked = '*' * (username.length - 2);
    
    return '$visibleStart$masked@$domain';
  }

  /// Mask phone number
  static String maskPhoneNumber(String phone) {
    if (phone.length <= 4) return phone;
    final visible = phone.substring(phone.length - 4);
    final masked = '*' * (phone.length - 4);
    return masked + visible;
  }

  /// Validate session token expiry
  static bool isTokenExpired(DateTime issuedAt, int expiryMinutes) {
    final now = DateTime.now();
    final expiryTime = issuedAt.add(Duration(minutes: expiryMinutes));
    return now.isAfter(expiryTime);
  }

  /// Generate a session ID
  static String generateSessionId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = DateTime.now().microsecond;
    final data = '$timestamp-$random';
    final bytes = utf8.encode(data);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Encode data to base64
  static String encodeBase64(String data) {
    final bytes = utf8.encode(data);
    return base64.encode(bytes);
  }

  /// Decode data from base64
  static String decodeBase64(String encoded) {
    final bytes = base64.decode(encoded);
    return utf8.decode(bytes);
  }

  /// Check if string contains SQL injection patterns
  static bool containsSqlInjection(String input) {
    final patterns = [
      r"('|(\\')|(--)|(%27)|(;)|(\*)|(\|))",
      r"(union|select|insert|update|delete|drop|create|alter|exec|execute)",
    ];
    
    final lowerInput = input.toLowerCase();
    
    for (final pattern in patterns) {
      if (RegExp(pattern, caseSensitive: false).hasMatch(lowerInput)) {
        return true;
      }
    }
    
    return false;
  }

  /// Check if string contains XSS patterns
  static bool containsXss(String input) {
    final patterns = [
      r'<script[^>]*>.*?</script>',
      r'javascript:',
      r'onerror\s*=',
      r'onload\s*=',
      r'<iframe',
    ];
    
    final lowerInput = input.toLowerCase();
    
    for (final pattern in patterns) {
      if (RegExp(pattern, caseSensitive: false).hasMatch(lowerInput)) {
        return true;
      }
    }
    
    return false;
  }

  /// Validate input for security threats
  static bool isSecureInput(String input) {
    return !containsSqlInjection(input) && !containsXss(input);
  }
}
