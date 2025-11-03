import 'constants.dart';

/// Validation utilities for form inputs
class Validators {
  /// Validates if a string is not empty
  static String? required(String? value, [String fieldName = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates email format
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }

  /// Validates email domain against allowed domains
  static String? emailDomain(String? value) {
    final emailError = email(value);
    if (emailError != null) return emailError;

    final domain = value!.split('@').last.toLowerCase();
    
    if (!AppConstants.allowedEmailDomains.contains(domain)) {
      return 'Email must be from: ${AppConstants.allowedEmailDomains.join(", ")}';
    }
    
    return null;
  }

  /// Validates phone number format
  static String? phone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    
    // Remove spaces, dashes, and parentheses
    final cleaned = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    
    // Check if it's a valid South African number
    final phoneRegex = RegExp(r'^(\+27|0)[0-9]{9}$');
    
    if (!phoneRegex.hasMatch(cleaned)) {
      return 'Please enter a valid phone number';
    }
    
    return null;
  }

  /// Validates PIN format
  static String? pin(String? value) {
    if (value == null || value.isEmpty) {
      return 'PIN is required';
    }
    
    if (value.length < AppConstants.minPinLength) {
      return 'PIN must be at least ${AppConstants.minPinLength} digits';
    }
    
    if (value.length > AppConstants.maxPinLength) {
      return 'PIN must be at most ${AppConstants.maxPinLength} digits';
    }
    
    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'PIN must contain only numbers';
    }
    
    return null;
  }

  /// Validates minimum length
  static String? minLength(String? value, int min, [String fieldName = 'This field']) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    
    if (value.length < min) {
      return '$fieldName must be at least $min characters';
    }
    
    return null;
  }

  /// Validates maximum length
  static String? maxLength(String? value, int max, [String fieldName = 'This field']) {
    if (value != null && value.length > max) {
      return '$fieldName must be at most $max characters';
    }
    
    return null;
  }

  /// Validates length range
  static String? lengthRange(String? value, int min, int max, [String fieldName = 'This field']) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    
    if (value.length < min || value.length > max) {
      return '$fieldName must be between $min and $max characters';
    }
    
    return null;
  }

  /// Validates numeric value
  static String? numeric(String? value, [String fieldName = 'This field']) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    
    if (double.tryParse(value) == null) {
      return '$fieldName must be a number';
    }
    
    return null;
  }

  /// Validates positive number
  static String? positiveNumber(String? value, [String fieldName = 'This field']) {
    final numericError = numeric(value, fieldName);
    if (numericError != null) return numericError;
    
    final number = double.parse(value!);
    if (number <= 0) {
      return '$fieldName must be greater than 0';
    }
    
    return null;
  }

  /// Validates non-negative number
  static String? nonNegativeNumber(String? value, [String fieldName = 'This field']) {
    final numericError = numeric(value, fieldName);
    if (numericError != null) return numericError;
    
    final number = double.parse(value!);
    if (number < 0) {
      return '$fieldName cannot be negative';
    }
    
    return null;
  }

  /// Validates number range
  static String? numberRange(String? value, double min, double max, [String fieldName = 'This field']) {
    final numericError = numeric(value, fieldName);
    if (numericError != null) return numericError;
    
    final number = double.parse(value!);
    if (number < min || number > max) {
      return '$fieldName must be between $min and $max';
    }
    
    return null;
  }

  /// Validates URL format
  static String? url(String? value) {
    if (value == null || value.isEmpty) {
      return 'URL is required';
    }
    
    final urlRegex = RegExp(
      r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$',
    );
    
    if (!urlRegex.hasMatch(value)) {
      return 'Please enter a valid URL';
    }
    
    return null;
  }

  /// Validates date format
  static String? date(String? value) {
    if (value == null || value.isEmpty) {
      return 'Date is required';
    }
    
    try {
      DateTime.parse(value);
      return null;
    } catch (e) {
      return 'Please enter a valid date';
    }
  }

  /// Validates that value matches another value (e.g., password confirmation)
  static String? match(String? value, String? otherValue, [String fieldName = 'Values']) {
    if (value != otherValue) {
      return '$fieldName do not match';
    }
    return null;
  }

  /// Validates client name
  static String? clientName(String? value) {
    return lengthRange(
      value,
      AppConstants.minClientNameLength,
      AppConstants.maxClientNameLength,
      'Client name',
    );
  }

  /// Validates product name
  static String? productName(String? value) {
    return lengthRange(
      value,
      AppConstants.minProductNameLength,
      AppConstants.maxProductNameLength,
      'Product name',
    );
  }

  /// Validates description
  static String? description(String? value) {
    return maxLength(value, AppConstants.maxDescriptionLength, 'Description');
  }

  /// Validates price
  static String? price(String? value) {
    final error = positiveNumber(value, 'Price');
    if (error != null) return error;
    
    final price = double.parse(value!);
    if (price > 1000000000) {
      return 'Price is too large';
    }
    
    return null;
  }

  /// Validates quantity
  static String? quantity(String? value) {
    final error = positiveNumber(value, 'Quantity');
    if (error != null) return error;
    
    final quantity = double.parse(value!);
    if (quantity > 1000000) {
      return 'Quantity is too large';
    }
    
    return null;
  }

  /// Validates discount percentage
  static String? discountPercentage(String? value) {
    return numberRange(value, 0, 100, 'Discount');
  }

  /// Validates VAT rate
  static String? vatRate(String? value) {
    return numberRange(value, 0, 100, 'VAT rate');
  }

  /// Combines multiple validators
  static String? Function(String?) combine(List<String? Function(String?)> validators) {
    return (String? value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }

  /// Validates conditionally based on a condition
  static String? Function(String?) conditional(
    bool condition,
    String? Function(String?) validator,
  ) {
    return (String? value) {
      if (condition) {
        return validator(value);
      }
      return null;
    };
  }
}

/// Common validation combinations
class CommonValidations {
  static String? Function(String?) requiredEmail() {
    return Validators.combine([
      Validators.required,
      Validators.email,
    ]);
  }

  static String? Function(String?) requiredEmailWithDomain() {
    return Validators.combine([
      Validators.required,
      Validators.emailDomain,
    ]);
  }

  static String? Function(String?) requiredPhone() {
    return Validators.combine([
      Validators.required,
      Validators.phone,
    ]);
  }

  static String? Function(String?) requiredPin() {
    return Validators.combine([
      Validators.required,
      Validators.pin,
    ]);
  }

  static String? Function(String?) requiredPrice() {
    return Validators.combine([
      Validators.required,
      Validators.price,
    ]);
  }

  static String? Function(String?) requiredQuantity() {
    return Validators.combine([
      Validators.required,
      Validators.quantity,
    ]);
  }

  static String? Function(String?) requiredClientName() {
    return Validators.combine([
      Validators.required,
      Validators.clientName,
    ]);
  }

  static String? Function(String?) requiredProductName() {
    return Validators.combine([
      Validators.required,
      Validators.productName,
    ]);
  }
}
