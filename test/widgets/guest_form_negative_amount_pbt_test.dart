import 'dart:math';
import 'package:flutter_test/flutter_test.dart';

/// Helper function to generate random test data
final _random = Random();

/// Generate a negative number
double _generateNegativeNumber() {
  // Generate negative numbers in various ranges
  final ranges = [
    () => -_random.nextDouble() * 1000000, // Large negative
    () => -_random.nextDouble() * 1000,    // Medium negative
    () => -_random.nextDouble() * 10,      // Small negative
    () => -0.01,                            // Very small negative
    () => -1.0,                             // Exactly -1
  ];
  
  return ranges[_random.nextInt(ranges.length)]();
}

/// Generate a positive number
double _generatePositiveNumber() {
  // Generate positive numbers in various ranges
  final ranges = [
    () => _random.nextDouble() * 1000000, // Large positive
    () => _random.nextDouble() * 1000,    // Medium positive
    () => _random.nextDouble() * 10,      // Small positive
    () => 0.01,                            // Very small positive
    () => 1.0,                             // Exactly 1
  ];
  
  return ranges[_random.nextInt(ranges.length)]();
}

/// Generate a non-negative number (>= 0)
double _generateNonNegativeNumber() {
  // Include zero and positive numbers
  if (_random.nextBool()) {
    return 0.0;
  }
  return _generatePositiveNumber();
}

/// Simulate the monthly rent validation logic from GuestFormSheet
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

/// Simulate the security deposit validation logic from GuestFormSheet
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

/// Property-Based Testing for Guest Form Negative Amount Validation
/// 
/// These tests verify universal properties that should hold across all valid
/// executions of the guest form amount validation, running each property test
/// with 100+ iterations to ensure correctness across a wide range of inputs.

void main() {
  group('Guest Form Negative Amount Validation Property-Based Tests', () {
    /// **Feature: guest-card-crud, Property 18: Negative amount validation fails**
    /// 
    /// For any negative number, submitting the edit form with that value as
    /// monthly rent or security deposit should display a validation error and
    /// prevent submission.
    /// 
    /// **Validates: Requirements 7.5**
    test('Property 18: Negative monthly rent validation fails', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a negative amount
        final negativeAmount = _generateNegativeNumber();
        final amountString = negativeAmount.toString();

        // Property: Negative monthly rent should fail validation
        final validationError = _validateMonthlyRent(amountString);
        
        expect(validationError, isNotNull,
            reason: 'Iteration $i: Negative monthly rent "$negativeAmount" should fail validation');
        
        expect(validationError, equals('Monthly rent must be positive'),
            reason: 'Iteration $i: Should return correct error message for negative rent');

        // Property: Form submission should be prevented
        final shouldAllowSubmission = validationError == null;
        expect(shouldAllowSubmission, isFalse,
            reason: 'Iteration $i: Form submission should be prevented for negative monthly rent "$negativeAmount"');
      }
    });

    /// **Feature: guest-card-crud, Property 18: Zero monthly rent validation fails**
    /// 
    /// Monthly rent must be positive (> 0), so zero should fail validation.
    /// 
    /// **Validates: Requirements 7.5**
    test('Property 18: Zero monthly rent validation fails', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Test zero in various formats
        final zeroFormats = [
          '0',
          '0.0',
          '0.00',
          '0.000',
          '00',
          '00.00',
        ];

        final zeroString = zeroFormats[_random.nextInt(zeroFormats.length)];

        // Property: Zero monthly rent should fail validation
        final validationError = _validateMonthlyRent(zeroString);
        
        expect(validationError, isNotNull,
            reason: 'Iteration $i: Zero monthly rent "$zeroString" should fail validation');
        
        expect(validationError, equals('Monthly rent must be positive'),
            reason: 'Iteration $i: Should return correct error message for zero rent');

        // Property: Form submission should be prevented
        final shouldAllowSubmission = validationError == null;
        expect(shouldAllowSubmission, isFalse,
            reason: 'Iteration $i: Form submission should be prevented for zero monthly rent');
      }
    });

    /// **Feature: guest-card-crud, Property 18: Positive monthly rent validation passes**
    /// 
    /// For any positive number (> 0), monthly rent validation should pass.
    /// 
    /// **Validates: Requirements 7.5**
    test('Property 18: Positive monthly rent validation passes', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a positive amount
        final positiveAmount = _generatePositiveNumber();
        final amountString = positiveAmount.toString();

        // Property: Positive monthly rent should pass validation
        final validationError = _validateMonthlyRent(amountString);
        
        expect(validationError, isNull,
            reason: 'Iteration $i: Positive monthly rent "$positiveAmount" should pass validation');

        // Property: Form submission should be allowed
        final shouldAllowSubmission = validationError == null;
        expect(shouldAllowSubmission, isTrue,
            reason: 'Iteration $i: Form submission should be allowed for positive monthly rent "$positiveAmount"');
      }
    });

    /// **Feature: guest-card-crud, Property 18: Negative security deposit validation fails**
    /// 
    /// For any negative number, submitting the edit form with that value as
    /// security deposit should display a validation error and prevent submission.
    /// 
    /// **Validates: Requirements 7.5**
    test('Property 18: Negative security deposit validation fails', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a negative amount
        final negativeAmount = _generateNegativeNumber();
        final amountString = negativeAmount.toString();

        // Property: Negative security deposit should fail validation
        final validationError = _validateSecurityDeposit(amountString);
        
        expect(validationError, isNotNull,
            reason: 'Iteration $i: Negative security deposit "$negativeAmount" should fail validation');
        
        expect(validationError, equals('Security deposit cannot be negative'),
            reason: 'Iteration $i: Should return correct error message for negative deposit');

        // Property: Form submission should be prevented
        final shouldAllowSubmission = validationError == null;
        expect(shouldAllowSubmission, isFalse,
            reason: 'Iteration $i: Form submission should be prevented for negative security deposit "$negativeAmount"');
      }
    });

    /// **Feature: guest-card-crud, Property 18: Non-negative security deposit validation passes**
    /// 
    /// For any non-negative number (>= 0), security deposit validation should pass.
    /// Security deposit can be zero.
    /// 
    /// **Validates: Requirements 7.5**
    test('Property 18: Non-negative security deposit validation passes', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a non-negative amount (including zero)
        final nonNegativeAmount = _generateNonNegativeNumber();
        final amountString = nonNegativeAmount.toString();

        // Property: Non-negative security deposit should pass validation
        final validationError = _validateSecurityDeposit(amountString);
        
        expect(validationError, isNull,
            reason: 'Iteration $i: Non-negative security deposit "$nonNegativeAmount" should pass validation');

        // Property: Form submission should be allowed
        final shouldAllowSubmission = validationError == null;
        expect(shouldAllowSubmission, isTrue,
            reason: 'Iteration $i: Form submission should be allowed for non-negative security deposit "$nonNegativeAmount"');
      }
    });

    /// **Feature: guest-card-crud, Property 18: Empty security deposit validation passes**
    /// 
    /// Security deposit is optional, so empty values should pass validation.
    /// 
    /// **Validates: Requirements 7.5**
    test('Property 18: Empty security deposit validation passes (optional field)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Test various empty scenarios
        final emptyValues = [
          null,
          '',
          '   ',
          '\t',
          '\n',
          '  \t  \n  ',
        ];

        final emptyValue = emptyValues[_random.nextInt(emptyValues.length)];

        // Property: Empty security deposit should pass validation (optional field)
        final validationError = _validateSecurityDeposit(emptyValue);
        
        expect(validationError, isNull,
            reason: 'Iteration $i: Empty security deposit should pass validation (optional field)');

        // Property: Form submission should be allowed with empty deposit
        final shouldAllowSubmission = validationError == null;
        expect(shouldAllowSubmission, isTrue,
            reason: 'Iteration $i: Form submission should be allowed with empty security deposit');
      }
    });

    /// **Feature: guest-card-crud, Property 18: Empty monthly rent validation fails**
    /// 
    /// Monthly rent is required, so empty values should fail validation.
    /// 
    /// **Validates: Requirements 7.5**
    test('Property 18: Empty monthly rent validation fails (required field)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Test various empty scenarios
        final emptyValues = [
          null,
          '',
          '   ',
          '\t',
          '\n',
          '  \t  \n  ',
        ];

        final emptyValue = emptyValues[_random.nextInt(emptyValues.length)];

        // Property: Empty monthly rent should fail validation (required field)
        final validationError = _validateMonthlyRent(emptyValue);
        
        expect(validationError, isNotNull,
            reason: 'Iteration $i: Empty monthly rent should fail validation (required field)');
        
        expect(validationError, equals('Enter monthly rent'),
            reason: 'Iteration $i: Should return correct error message for empty rent');

        // Property: Form submission should be prevented
        final shouldAllowSubmission = validationError == null;
        expect(shouldAllowSubmission, isFalse,
            reason: 'Iteration $i: Form submission should be prevented with empty monthly rent');
      }
    });

    /// **Feature: guest-card-crud, Property 18: Invalid format validation fails**
    /// 
    /// Non-numeric strings should fail validation for both fields.
    /// 
    /// **Validates: Requirements 7.5**
    test('Property 18: Invalid format validation fails', () async {
      const iterations = 100;

      final invalidFormats = [
        'abc',
        'not a number',
        '12.34.56',
        '1,000',
        r'$100',
        '100₦',
        'one hundred',
      ];

      for (int i = 0; i < iterations; i++) {
        final invalidString = invalidFormats[_random.nextInt(invalidFormats.length)];

        // Property: Invalid format should fail monthly rent validation
        final rentError = _validateMonthlyRent(invalidString);
        expect(rentError, isNotNull,
            reason: 'Iteration $i: Invalid format "$invalidString" should fail monthly rent validation');
        expect(rentError, equals('Enter a valid amount'),
            reason: 'Iteration $i: Should return correct error message for invalid rent format');

        // Property: Invalid format should fail security deposit validation
        final depositError = _validateSecurityDeposit(invalidString);
        expect(depositError, isNotNull,
            reason: 'Iteration $i: Invalid format "$invalidString" should fail security deposit validation');
        expect(depositError, equals('Enter a valid amount'),
            reason: 'Iteration $i: Should return correct error message for invalid deposit format');
      }
    });

    /// **Feature: guest-card-crud, Property 18: Whitespace handling**
    /// 
    /// Amounts with leading/trailing whitespace should be trimmed before validation.
    /// 
    /// **Validates: Requirements 7.5**
    test('Property 18: Amounts with whitespace are trimmed before validation', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a positive amount and add whitespace
        final positiveAmount = _generatePositiveNumber();
        final whitespaceVariations = [
          ' ${positiveAmount.toString()}',
          '${positiveAmount.toString()} ',
          ' ${positiveAmount.toString()} ',
          '  ${positiveAmount.toString()}  ',
          '\t${positiveAmount.toString()}\t',
          '\n${positiveAmount.toString()}\n',
        ];

        final amountWithWhitespace = whitespaceVariations[_random.nextInt(whitespaceVariations.length)];

        // Property: Amount with whitespace should pass validation after trimming
        final rentError = _validateMonthlyRent(amountWithWhitespace);
        expect(rentError, isNull,
            reason: 'Iteration $i: Positive rent with whitespace "$amountWithWhitespace" should pass validation after trimming');

        final depositError = _validateSecurityDeposit(amountWithWhitespace);
        expect(depositError, isNull,
            reason: 'Iteration $i: Positive deposit with whitespace "$amountWithWhitespace" should pass validation after trimming');

        // Verify it's the same as validating the trimmed version
        final trimmedRentError = _validateMonthlyRent(amountWithWhitespace.trim());
        expect(rentError, equals(trimmedRentError),
            reason: 'Iteration $i: Rent validation should be consistent with trimmed version');

        final trimmedDepositError = _validateSecurityDeposit(amountWithWhitespace.trim());
        expect(depositError, equals(trimmedDepositError),
            reason: 'Iteration $i: Deposit validation should be consistent with trimmed version');
      }
    });

    /// **Feature: guest-card-crud, Property 18: Specific edge cases**
    /// 
    /// Test specific edge cases that should have predictable behavior.
    /// 
    /// **Validates: Requirements 7.5**
    test('Property 18: Specific edge cases have correct validation', () async {
      // Test specific values
      final testCases = [
        // (value, shouldPassRent, shouldPassDeposit)
        ('0', false, true),           // Zero: fails rent, passes deposit
        ('0.0', false, true),         // Zero decimal: fails rent, passes deposit
        ('-0', false, true),          // Negative zero: fails rent, passes deposit
        ('-0.0', false, true),        // Negative zero decimal: fails rent, passes deposit
        ('0.01', true, true),         // Smallest positive: passes both
        ('-0.01', false, false),      // Smallest negative: fails both
        ('1', true, true),            // One: passes both
        ('-1', false, false),         // Negative one: fails both
        ('1000000', true, true),      // Large positive: passes both
        ('-1000000', false, false),   // Large negative: fails both
        ('0.001', true, true),        // Very small positive: passes both
        ('-0.001', false, false),     // Very small negative: fails both
      ];

      for (int i = 0; i < testCases.length; i++) {
        final (value, shouldPassRent, shouldPassDeposit) = testCases[i];

        // Test monthly rent
        final rentError = _validateMonthlyRent(value);
        if (shouldPassRent) {
          expect(rentError, isNull,
              reason: 'Case $i: Value "$value" should pass monthly rent validation');
        } else {
          expect(rentError, isNotNull,
              reason: 'Case $i: Value "$value" should fail monthly rent validation');
        }

        // Test security deposit
        final depositError = _validateSecurityDeposit(value);
        if (shouldPassDeposit) {
          expect(depositError, isNull,
              reason: 'Case $i: Value "$value" should pass security deposit validation');
        } else {
          expect(depositError, isNotNull,
              reason: 'Case $i: Value "$value" should fail security deposit validation');
        }
      }
    });
  });
}
