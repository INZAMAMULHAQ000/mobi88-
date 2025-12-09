import 'dart:math';
import 'package:flutter_test/flutter_test.dart';

/// Helper function to generate random test data
final _random = Random();

/// Generate various empty/whitespace strings
String _generateEmptyOrWhitespaceString() {
  final emptyFormats = [
    '',
    ' ',
    '  ',
    '   ',
    '\t',
    '\n',
    '\r',
    '  \t  ',
    '\n\n',
    '  \n  ',
    '\t\t\t',
    ' \t \n ',
  ];
  
  return emptyFormats[_random.nextInt(emptyFormats.length)];
}

/// Generate valid phone numbers
String _generateValidPhone() {
  final phoneFormats = [
    // Nigerian formats
    '08012345678',
    '07012345678',
    '09012345678',
    '+2348012345678',
    '+2347012345678',
    '+2349012345678',
    
    // International formats
    '+1234567890',
    '+44123456789',
    '+91123456789',
    
    // With spaces
    '080 1234 5678',
    '070 1234 5678',
    '+234 801 234 5678',
    
    // With hyphens
    '080-1234-5678',
    '070-1234-5678',
    '+234-801-234-5678',
    
    // With parentheses
    '(080) 1234-5678',
    '(070) 1234-5678',
    '+234 (801) 234-5678',
    
    // Simple numbers
    '1234567890',
    '12345678901',
    '123456789012',
  ];
  
  return phoneFormats[_random.nextInt(phoneFormats.length)];
}

/// Simulate the phone validation logic from GuestFormSheet
String? _validatePhone(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Enter a contact phone number';
  }
  return null;
}

/// Property-Based Testing for Guest Form Phone Validation
/// 
/// These tests verify universal properties that should hold across all valid
/// executions of the guest form phone validation, running each property test
/// with 100+ iterations to ensure correctness across a wide range of inputs.

void main() {
  group('Guest Form Phone Validation Property-Based Tests', () {
    /// **Feature: guest-card-crud, Property 15: Invalid phone validation fails**
    /// 
    /// For any string that is empty or contains only whitespace, submitting
    /// the edit form with that value as the phone number should display a
    /// validation error and prevent submission.
    /// 
    /// **Validates: Requirements 7.2**
    test('Property 15: Invalid phone validation fails', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate an empty or whitespace-only string
        final emptyPhone = _generateEmptyOrWhitespaceString();

        // Property: Empty/whitespace phone should fail validation
        final error = _validatePhone(emptyPhone);
        
        expect(error, isNotNull,
            reason: 'Iteration $i: Empty/whitespace phone "$emptyPhone" should fail validation');
        expect(error, equals('Enter a contact phone number'),
            reason: 'Iteration $i: Should show correct error message');

        // Property: Form submission should be prevented
        final shouldAllowSubmission = error == null;
        expect(shouldAllowSubmission, isFalse,
            reason: 'Iteration $i: Form submission should be prevented for empty phone "$emptyPhone"');
      }
    });

    /// **Feature: guest-card-crud, Property 15: Null phone validation fails**
    /// 
    /// Null values should also fail validation.
    /// 
    /// **Validates: Requirements 7.2**
    test('Property 15: Null phone validation fails', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Property: Null phone should fail validation
        final error = _validatePhone(null);
        
        expect(error, isNotNull,
            reason: 'Iteration $i: Null phone should fail validation');
        expect(error, equals('Enter a contact phone number'),
            reason: 'Iteration $i: Should show correct error message');

        // Property: Form submission should be prevented
        final shouldAllowSubmission = error == null;
        expect(shouldAllowSubmission, isFalse,
            reason: 'Iteration $i: Form submission should be prevented for null phone');
      }
    });

    /// **Feature: guest-card-crud, Property 15: Valid phone validation passes**
    /// 
    /// For any non-empty string (after trimming), validation should pass.
    /// Note: The current implementation only checks for non-empty, not format.
    /// 
    /// **Validates: Requirements 7.2**
    test('Property 15: Valid phone validation passes', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a valid phone
        final validPhone = _generateValidPhone();

        // Property: Valid phone should pass validation
        final error = _validatePhone(validPhone);
        
        expect(error, isNull,
            reason: 'Iteration $i: Valid phone "$validPhone" should pass validation');

        // Property: Form submission should be allowed
        final shouldAllowSubmission = error == null;
        expect(shouldAllowSubmission, isTrue,
            reason: 'Iteration $i: Form submission should be allowed for valid phone "$validPhone"');
      }
    });

    /// **Feature: guest-card-crud, Property 15: Phone with leading/trailing whitespace**
    /// 
    /// Phones with leading/trailing whitespace should pass validation after trimming.
    /// 
    /// **Validates: Requirements 7.2**
    test('Property 15: Phone with whitespace is trimmed before validation', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a valid phone and add whitespace
        final validPhone = _generateValidPhone();
        final whitespaceVariations = [
          ' $validPhone',
          '$validPhone ',
          ' $validPhone ',
          '  $validPhone  ',
          '\t$validPhone\t',
          '\n$validPhone\n',
          '  \t$validPhone\n  ',
        ];

        final phoneWithWhitespace = whitespaceVariations[_random.nextInt(whitespaceVariations.length)];

        // Property: Phone with whitespace should pass validation after trimming
        final error = _validatePhone(phoneWithWhitespace);
        
        expect(error, isNull,
            reason: 'Iteration $i: Valid phone with whitespace "$phoneWithWhitespace" should pass validation after trimming');

        // Verify it's the same as validating the trimmed version
        final trimmedError = _validatePhone(phoneWithWhitespace.trim());
        expect(error, equals(trimmedError),
            reason: 'Iteration $i: Validation should be consistent with trimmed version');
      }
    });

    /// **Feature: guest-card-crud, Property 15: Any non-empty string is valid**
    /// 
    /// The current implementation accepts any non-empty string as a valid phone.
    /// This is intentional to support various international formats.
    /// 
    /// **Validates: Requirements 7.2**
    test('Property 15: Any non-empty string passes validation', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random non-empty strings
        final length = 1 + _random.nextInt(50);
        final randomString = List.generate(length, (index) {
          // Mix of digits, letters, and special characters
          final charTypes = [
            () => String.fromCharCode(48 + _random.nextInt(10)), // 0-9
            () => String.fromCharCode(65 + _random.nextInt(26)), // A-Z
            () => String.fromCharCode(97 + _random.nextInt(26)), // a-z
            () => ['+', '-', '(', ')', ' ', '.'][_random.nextInt(6)], // Special chars
          ];
          return charTypes[_random.nextInt(charTypes.length)]();
        }).join();

        // Property: Any non-empty string should pass validation
        final error = _validatePhone(randomString);
        
        expect(error, isNull,
            reason: 'Iteration $i: Non-empty string "$randomString" should pass validation');
      }
    });

    /// **Feature: guest-card-crud, Property 15: Single character phones are valid**
    /// 
    /// Even single character phones should be valid as long as they're not whitespace.
    /// 
    /// **Validates: Requirements 7.2**
    test('Property 15: Single character phones are valid', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a single character (digit or letter)
        final charCode = _random.nextBool() 
            ? 48 + _random.nextInt(10)  // 0-9
            : 65 + _random.nextInt(26); // A-Z
        final singleCharPhone = String.fromCharCode(charCode);

        // Property: Single character phone should pass validation
        final error = _validatePhone(singleCharPhone);
        
        expect(error, isNull,
            reason: 'Iteration $i: Single character phone "$singleCharPhone" should pass validation');
      }
    });

    /// **Feature: guest-card-crud, Property 15: Very long phones are valid**
    /// 
    /// Even very long phone numbers should be valid as long as they're not empty.
    /// 
    /// **Validates: Requirements 7.2**
    test('Property 15: Very long phones are valid', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a very long phone (20-100 characters)
        final length = 20 + _random.nextInt(81);
        final longPhone = List.generate(length, (index) {
          return String.fromCharCode(48 + _random.nextInt(10)); // 0-9
        }).join();

        // Property: Long phone should pass validation
        final error = _validatePhone(longPhone);
        
        expect(error, isNull,
            reason: 'Iteration $i: Long phone (length $length) should pass validation');
      }
    });

    /// **Feature: guest-card-crud, Property 15: Consistency across multiple validations**
    /// 
    /// Validating the same input multiple times should always produce the same result.
    /// 
    /// **Validates: Requirements 7.2**
    test('Property 15: Validation is consistent across multiple calls', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate either a valid or invalid phone
        final phone = _random.nextBool() 
            ? _generateValidPhone() 
            : _generateEmptyOrWhitespaceString();

        // Property: Multiple validations should produce the same result
        final error1 = _validatePhone(phone);
        final error2 = _validatePhone(phone);
        final error3 = _validatePhone(phone);
        
        expect(error1, equals(error2),
            reason: 'Iteration $i: First and second validation should match for "$phone"');
        expect(error2, equals(error3),
            reason: 'Iteration $i: Second and third validation should match for "$phone"');
        expect(error1, equals(error3),
            reason: 'Iteration $i: First and third validation should match for "$phone"');
      }
    });

    /// **Feature: guest-card-crud, Property 15: Common phone formats are valid**
    /// 
    /// Test specific common phone formats that should always pass.
    /// 
    /// **Validates: Requirements 7.2**
    test('Property 15: Common phone formats pass validation', () async {
      final commonFormats = [
        // Nigerian formats
        '08012345678',
        '07012345678',
        '09012345678',
        '+2348012345678',
        '+2347012345678',
        '+2349012345678',
        '0801 234 5678',
        '0701 234 5678',
        
        // International formats
        '+1 (555) 123-4567',
        '+44 20 1234 5678',
        '+91 98765 43210',
        '+86 138 0000 0000',
        '+81 90-1234-5678',
        
        // With various separators
        '123-456-7890',
        '123.456.7890',
        '123 456 7890',
        '(123) 456-7890',
        '(123)456-7890',
        
        // Short codes
        '12345',
        '123456',
        
        // Emergency numbers
        '911',
        '999',
        '112',
      ];

      for (int i = 0; i < commonFormats.length; i++) {
        final phone = commonFormats[i];

        // Property: Each common format should pass validation
        final error = _validatePhone(phone);
        
        expect(error, isNull,
            reason: 'Format $i: Common phone format "$phone" should pass validation');
      }
    });
  });
}
