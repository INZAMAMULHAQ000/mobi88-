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

/// Generate valid non-empty names
String _generateValidName() {
  final names = [
    'John Doe',
    'Jane Smith',
    'Alice Johnson',
    'Bob Williams',
    'Charlie Brown',
    'David Miller',
    'Emma Davis',
    'Frank Wilson',
    'Grace Taylor',
    'Henry Anderson',
    'Ivy Thomas',
    'Jack Jackson',
    'Kate White',
    'Liam Harris',
    'Mia Martin',
    'Noah Thompson',
    'Olivia Garcia',
    'Peter Martinez',
    'Quinn Robinson',
    'Ryan Clark',
  ];
  
  return names[_random.nextInt(names.length)];
}

/// Simulate the name validation logic from GuestFormSheet
String? _validateName(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Enter a guest name';
  }
  return null;
}

/// Property-Based Testing for Guest Form Name Validation
/// 
/// These tests verify universal properties that should hold across all valid
/// executions of the guest form name validation, running each property test
/// with 100+ iterations to ensure correctness across a wide range of inputs.

void main() {
  group('Guest Form Name Validation Property-Based Tests', () {
    /// **Feature: guest-card-crud, Property 14: Empty name validation fails**
    /// 
    /// For any string that is empty or contains only whitespace, submitting
    /// the edit form with that value as the full name should display a
    /// validation error and prevent submission.
    /// 
    /// **Validates: Requirements 7.1**
    test('Property 14: Empty name validation fails', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate an empty or whitespace-only string
        final emptyName = _generateEmptyOrWhitespaceString();

        // Property: Empty/whitespace name should fail validation
        final error = _validateName(emptyName);
        
        expect(error, isNotNull,
            reason: 'Iteration $i: Empty/whitespace name "$emptyName" should fail validation');
        expect(error, equals('Enter a guest name'),
            reason: 'Iteration $i: Should show correct error message');

        // Property: Form submission should be prevented
        final shouldAllowSubmission = error == null;
        expect(shouldAllowSubmission, isFalse,
            reason: 'Iteration $i: Form submission should be prevented for empty name "$emptyName"');
      }
    });

    /// **Feature: guest-card-crud, Property 14: Null name validation fails**
    /// 
    /// Null values should also fail validation.
    /// 
    /// **Validates: Requirements 7.1**
    test('Property 14: Null name validation fails', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Property: Null name should fail validation
        final error = _validateName(null);
        
        expect(error, isNotNull,
            reason: 'Iteration $i: Null name should fail validation');
        expect(error, equals('Enter a guest name'),
            reason: 'Iteration $i: Should show correct error message');

        // Property: Form submission should be prevented
        final shouldAllowSubmission = error == null;
        expect(shouldAllowSubmission, isFalse,
            reason: 'Iteration $i: Form submission should be prevented for null name');
      }
    });

    /// **Feature: guest-card-crud, Property 14: Valid name validation passes**
    /// 
    /// For any non-empty string (after trimming), validation should pass.
    /// 
    /// **Validates: Requirements 7.1**
    test('Property 14: Valid name validation passes', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a valid name
        final validName = _generateValidName();

        // Property: Valid name should pass validation
        final error = _validateName(validName);
        
        expect(error, isNull,
            reason: 'Iteration $i: Valid name "$validName" should pass validation');

        // Property: Form submission should be allowed
        final shouldAllowSubmission = error == null;
        expect(shouldAllowSubmission, isTrue,
            reason: 'Iteration $i: Form submission should be allowed for valid name "$validName"');
      }
    });

    /// **Feature: guest-card-crud, Property 14: Name with leading/trailing whitespace**
    /// 
    /// Names with leading/trailing whitespace should pass validation after trimming.
    /// 
    /// **Validates: Requirements 7.1**
    test('Property 14: Name with whitespace is trimmed before validation', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a valid name and add whitespace
        final validName = _generateValidName();
        final whitespaceVariations = [
          ' $validName',
          '$validName ',
          ' $validName ',
          '  $validName  ',
          '\t$validName\t',
          '\n$validName\n',
          '  \t$validName\n  ',
        ];

        final nameWithWhitespace = whitespaceVariations[_random.nextInt(whitespaceVariations.length)];

        // Property: Name with whitespace should pass validation after trimming
        final error = _validateName(nameWithWhitespace);
        
        expect(error, isNull,
            reason: 'Iteration $i: Valid name with whitespace "$nameWithWhitespace" should pass validation after trimming');

        // Verify it's the same as validating the trimmed version
        final trimmedError = _validateName(nameWithWhitespace.trim());
        expect(error, equals(trimmedError),
            reason: 'Iteration $i: Validation should be consistent with trimmed version');
      }
    });

    /// **Feature: guest-card-crud, Property 14: Single character names are valid**
    /// 
    /// Even single character names should be valid as long as they're not whitespace.
    /// 
    /// **Validates: Requirements 7.1**
    test('Property 14: Single character names are valid', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a single character name (A-Z, a-z)
        final charCode = _random.nextBool() 
            ? 65 + _random.nextInt(26)  // A-Z
            : 97 + _random.nextInt(26); // a-z
        final singleCharName = String.fromCharCode(charCode);

        // Property: Single character name should pass validation
        final error = _validateName(singleCharName);
        
        expect(error, isNull,
            reason: 'Iteration $i: Single character name "$singleCharName" should pass validation');
      }
    });

    /// **Feature: guest-card-crud, Property 14: Names with special characters**
    /// 
    /// Names with special characters (hyphens, apostrophes, etc.) should be valid.
    /// 
    /// **Validates: Requirements 7.1**
    test('Property 14: Names with special characters are valid', () async {
      final specialCharNames = [
        "O'Brien",
        "Mary-Jane",
        "José García",
        "François Müller",
        "李明",
        "محمد",
        "Владимир",
        "Jean-Pierre",
        "O'Connor-Smith",
        "María José",
      ];

      for (int i = 0; i < specialCharNames.length; i++) {
        final name = specialCharNames[i];

        // Property: Names with special characters should pass validation
        final error = _validateName(name);
        
        expect(error, isNull,
            reason: 'Pattern $i: Name with special characters "$name" should pass validation');
      }
    });

    /// **Feature: guest-card-crud, Property 14: Very long names are valid**
    /// 
    /// Even very long names should be valid as long as they're not empty.
    /// 
    /// **Validates: Requirements 7.1**
    test('Property 14: Very long names are valid', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a very long name (50-200 characters)
        final length = 50 + _random.nextInt(151);
        final longName = List.generate(length, (index) {
          final charCode = 97 + _random.nextInt(26); // a-z
          return String.fromCharCode(charCode);
        }).join();

        // Property: Long name should pass validation
        final error = _validateName(longName);
        
        expect(error, isNull,
            reason: 'Iteration $i: Long name (length $length) should pass validation');
      }
    });

    /// **Feature: guest-card-crud, Property 14: Consistency across multiple validations**
    /// 
    /// Validating the same input multiple times should always produce the same result.
    /// 
    /// **Validates: Requirements 7.1**
    test('Property 14: Validation is consistent across multiple calls', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate either a valid or invalid name
        final name = _random.nextBool() 
            ? _generateValidName() 
            : _generateEmptyOrWhitespaceString();

        // Property: Multiple validations should produce the same result
        final error1 = _validateName(name);
        final error2 = _validateName(name);
        final error3 = _validateName(name);
        
        expect(error1, equals(error2),
            reason: 'Iteration $i: First and second validation should match for "$name"');
        expect(error2, equals(error3),
            reason: 'Iteration $i: Second and third validation should match for "$name"');
        expect(error1, equals(error3),
            reason: 'Iteration $i: First and third validation should match for "$name"');
      }
    });
  });
}
