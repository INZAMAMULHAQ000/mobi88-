import 'package:flutter_test/flutter_test.dart';

/// Validation logic extracted from GuestFormSheet for testing
/// These functions mirror the validation logic in the actual form

/// Validate guest name (required, non-empty after trim)
String? _validateName(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Enter a guest name';
  }
  return null;
}

/// Validate phone number (required, non-empty after trim)
String? _validatePhone(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Enter a contact phone number';
  }
  return null;
}

/// Validate email (optional, but must be valid format if provided)
String? _validateEmail(String? value) {
  // Email is optional, so empty is valid
  if (value == null || value.trim().isEmpty) {
    return null;
  }
  // Check for @ symbol and domain (no spaces allowed)
  final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  if (!emailRegex.hasMatch(value.trim())) {
    return 'Enter a valid email address';
  }
  return null;
}

/// Validate monthly rent (required, must be positive)
String? _validateMonthlyRent(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Enter monthly rent';
  }
  final parsed = double.tryParse(value.trim());
  if (parsed == null) {
    return 'Enter a valid amount';
  }
  if (parsed <= 0) {
    return 'Monthly rent must be positive';
  }
  return null;
}

/// Validate security deposit (optional, must be non-negative if provided)
String? _validateSecurityDeposit(String? value) {
  // Security deposit is optional
  if (value == null || value.trim().isEmpty) {
    return null;
  }
  final parsed = double.tryParse(value.trim());
  if (parsed == null) {
    return 'Enter a valid amount';
  }
  if (parsed < 0) {
    return 'Security deposit cannot be negative';
  }
  return null;
}

/// Validate date range (end date must be after start date)
bool _validateDateRange(DateTime startDate, DateTime endDate) {
  return endDate.isAfter(startDate);
}

void main() {
  group('GuestFormSheet Validation Unit Tests', () {

    test('Empty name validation - should show error', () {
      final error = _validateName('');
      expect(error, equals('Enter a guest name'));
    });

    test('Whitespace-only name validation - should show error', () {
      final error = _validateName('   ');
      expect(error, equals('Enter a guest name'));
    });

    test('Null name validation - should show error', () {
      final error = _validateName(null);
      expect(error, equals('Enter a guest name'));
    });

    test('Valid name validation - should pass', () {
      final error = _validateName('John Doe');
      expect(error, isNull);
    });

    test('Empty phone validation - should show error', () {
      final error = _validatePhone('');
      expect(error, equals('Enter a contact phone number'));
    });

    test('Whitespace-only phone validation - should show error', () {
      final error = _validatePhone('  ');
      expect(error, equals('Enter a contact phone number'));
    });

    test('Null phone validation - should show error', () {
      final error = _validatePhone(null);
      expect(error, equals('Enter a contact phone number'));
    });

    test('Valid phone validation - should pass', () {
      final error = _validatePhone('1234567890');
      expect(error, isNull);
    });

    test('Invalid email format - missing @ symbol', () {
      final error = _validateEmail('invalidemail.com');
      expect(error, equals('Enter a valid email address'));
    });

    test('Invalid email format - missing domain', () {
      final error = _validateEmail('user@');
      expect(error, equals('Enter a valid email address'));
    });

    test('Invalid email format - missing local part', () {
      final error = _validateEmail('@domain.com');
      expect(error, equals('Enter a valid email address'));
    });

    test('Invalid email format - missing TLD', () {
      final error = _validateEmail('user@domain');
      expect(error, equals('Enter a valid email address'));
    });

    test('Invalid email format - spaces in email', () {
      final error = _validateEmail('user @example.com');
      expect(error, equals('Enter a valid email address'));
    });

    test('Invalid email format - multiple @ symbols', () {
      final error = _validateEmail('user@@domain.com');
      expect(error, equals('Enter a valid email address'));
    });

    test('Empty email is valid (optional field)', () {
      final error = _validateEmail('');
      expect(error, isNull);
    });

    test('Null email is valid (optional field)', () {
      final error = _validateEmail(null);
      expect(error, isNull);
    });

    test('Whitespace-only email is valid (optional field)', () {
      final error = _validateEmail('   ');
      expect(error, isNull);
    });

    test('Valid email format - standard', () {
      final error = _validateEmail('user@example.com');
      expect(error, isNull);
    });

    test('Valid email format - with dots', () {
      final error = _validateEmail('john.doe@example.com');
      expect(error, isNull);
    });

    test('Valid email format - with numbers', () {
      final error = _validateEmail('user123@example.com');
      expect(error, isNull);
    });

    test('Negative monthly rent - should show error', () {
      final error = _validateMonthlyRent('-100');
      expect(error, equals('Monthly rent must be positive'));
    });

    test('Zero monthly rent - should show error', () {
      final error = _validateMonthlyRent('0');
      expect(error, equals('Monthly rent must be positive'));
    });

    test('Empty monthly rent - should show error', () {
      final error = _validateMonthlyRent('');
      expect(error, equals('Enter monthly rent'));
    });

    test('Invalid monthly rent format - should show error', () {
      final error = _validateMonthlyRent('abc');
      expect(error, equals('Enter a valid amount'));
    });

    test('Valid monthly rent - should pass', () {
      final error = _validateMonthlyRent('1000');
      expect(error, isNull);
    });

    test('Valid monthly rent with decimals - should pass', () {
      final error = _validateMonthlyRent('1000.50');
      expect(error, isNull);
    });

    test('Negative security deposit - should show error', () {
      final error = _validateSecurityDeposit('-500');
      expect(error, equals('Security deposit cannot be negative'));
    });

    test('Zero security deposit is valid', () {
      final error = _validateSecurityDeposit('0');
      expect(error, isNull);
    });

    test('Empty security deposit is valid (optional)', () {
      final error = _validateSecurityDeposit('');
      expect(error, isNull);
    });

    test('Invalid security deposit format - should show error', () {
      final error = _validateSecurityDeposit('xyz');
      expect(error, equals('Enter a valid amount'));
    });

    test('Valid security deposit - should pass', () {
      final error = _validateSecurityDeposit('500');
      expect(error, isNull);
    });

    test('Valid security deposit with decimals - should pass', () {
      final error = _validateSecurityDeposit('500.75');
      expect(error, isNull);
    });

    test('Date range validation - end before start should fail', () {
      final startDate = DateTime(2024, 1, 15);
      final endDate = DateTime(2024, 1, 10);
      final isValid = _validateDateRange(startDate, endDate);
      expect(isValid, isFalse);
    });

    test('Date range validation - end equals start should fail', () {
      final startDate = DateTime(2024, 1, 15);
      final endDate = DateTime(2024, 1, 15);
      final isValid = _validateDateRange(startDate, endDate);
      expect(isValid, isFalse);
    });

    test('Date range validation - end after start should pass', () {
      final startDate = DateTime(2024, 1, 15);
      final endDate = DateTime(2024, 2, 15);
      final isValid = _validateDateRange(startDate, endDate);
      expect(isValid, isTrue);
    });

    test('Date range validation - one day difference should pass', () {
      final startDate = DateTime(2024, 1, 15);
      final endDate = DateTime(2024, 1, 16);
      final isValid = _validateDateRange(startDate, endDate);
      expect(isValid, isTrue);
    });
  });
}
