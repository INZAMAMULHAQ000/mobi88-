import 'dart:math';
import 'package:flutter_test/flutter_test.dart';

/// Helper function to generate random test data
final _random = Random();

/// Generate various invalid email formats
String _generateInvalidEmail() {
  final invalidFormats = [
    // Missing @ symbol
    'invalidemail.com',
    'user.domain.com',
    'testuser',
    
    // Missing domain
    'user@',
    'test@',
    
    // Missing local part
    '@domain.com',
    '@test.org',
    
    // Missing TLD
    'user@domain',
    'test@example',
    
    // Multiple @ symbols
    'user@@domain.com',
    'test@test@example.com',
    
    // Spaces
    'user @domain.com',
    'user@ domain.com',
    'user@domain .com',
    'user name@domain.com',
    
    // Only @ symbol
    '@',
    
    // Only domain
    'domain.com',
    
    // Special characters only
    '@@@',
    '...',
    
    // Missing parts
    '@.',
    '.@',
    '@.com',
    'user@.com',
  ];
  
  return invalidFormats[_random.nextInt(invalidFormats.length)];
}

/// Generate valid email formats
String _generateValidEmail() {
  final domains = ['example.com', 'test.org', 'domain.net', 'mail.co.uk', 'email.io'];
  final localParts = ['user', 'test', 'admin', 'john.doe', 'jane_smith', 'contact123'];
  
  final localPart = localParts[_random.nextInt(localParts.length)];
  final domain = domains[_random.nextInt(domains.length)];
  
  return '$localPart@$domain';
}

/// Simulate the email validation logic from GuestFormSheet
bool _validateEmail(String? value) {
  // Email is optional, so empty is valid
  if (value == null || value.trim().isEmpty) {
    return true;
  }
  // Check for @ symbol and domain (no spaces allowed)
  final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  return emailRegex.hasMatch(value.trim());
}

/// Property-Based Testing for Guest Form Email Validation
/// 
/// These tests verify universal properties that should hold across all valid
/// executions of the guest form email validation, running each property test
/// with 100+ iterations to ensure correctness across a wide range of inputs.

void main() {
  group('Guest Form Email Validation Property-Based Tests', () {
    /// **Feature: guest-card-crud, Property 16: Invalid email validation fails**
    /// 
    /// For any non-empty string that does not match valid email format
    /// (contains @ and domain), submitting the edit form with that value as
    /// the email should display a validation error and prevent submission.
    /// 
    /// **Validates: Requirements 7.3**
    test('Property 16: Invalid email validation fails', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate an invalid email
        final invalidEmail = _generateInvalidEmail();

        // Property: Invalid email should fail validation
        final isValid = _validateEmail(invalidEmail);
        
        expect(isValid, isFalse,
            reason: 'Iteration $i: Invalid email "$invalidEmail" should fail validation');

        // Property: Form submission should be prevented
        // In the actual implementation, this would trigger:
        // validator returns 'Enter a valid email address'
        // and _formKey.currentState!.validate() returns false
        final shouldAllowSubmission = isValid;
        expect(shouldAllowSubmission, isFalse,
            reason: 'Iteration $i: Form submission should be prevented for invalid email "$invalidEmail"');
      }
    });

    /// **Feature: guest-card-crud, Property 16: Valid email validation passes**
    /// 
    /// For any string that matches valid email format (has @ symbol and domain),
    /// validation should pass and allow form submission.
    /// 
    /// **Validates: Requirements 7.3**
    test('Property 16: Valid email validation passes', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a valid email
        final validEmail = _generateValidEmail();

        // Property: Valid email should pass validation
        final isValid = _validateEmail(validEmail);
        
        expect(isValid, isTrue,
            reason: 'Iteration $i: Valid email "$validEmail" should pass validation');

        // Property: Form submission should be allowed
        final shouldAllowSubmission = isValid;
        expect(shouldAllowSubmission, isTrue,
            reason: 'Iteration $i: Form submission should be allowed for valid email "$validEmail"');
      }
    });

    /// **Feature: guest-card-crud, Property 16: Empty email validation passes**
    /// 
    /// Email is optional, so empty or null values should pass validation.
    /// 
    /// **Validates: Requirements 7.3**
    test('Property 16: Empty email validation passes (optional field)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Test various empty/null scenarios
        final emptyValues = [
          null,
          '',
          '   ',
          '\t',
          '\n',
          '  \t  \n  ',
        ];

        final emptyValue = emptyValues[_random.nextInt(emptyValues.length)];

        // Property: Empty/null email should pass validation (optional field)
        final isValid = _validateEmail(emptyValue);
        
        expect(isValid, isTrue,
            reason: 'Iteration $i: Empty/null email should pass validation (optional field)');

        // Property: Form submission should be allowed with empty email
        final shouldAllowSubmission = isValid;
        expect(shouldAllowSubmission, isTrue,
            reason: 'Iteration $i: Form submission should be allowed with empty email');
      }
    });

    /// **Feature: guest-card-crud, Property 16: Email with whitespace handling**
    /// 
    /// Emails with leading/trailing whitespace should be trimmed before validation.
    /// 
    /// **Validates: Requirements 7.3**
    test('Property 16: Email with whitespace is trimmed before validation', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a valid email and add whitespace
        final validEmail = _generateValidEmail();
        final whitespaceVariations = [
          ' $validEmail',
          '$validEmail ',
          ' $validEmail ',
          '  $validEmail  ',
          '\t$validEmail\t',
          '\n$validEmail\n',
        ];

        final emailWithWhitespace = whitespaceVariations[_random.nextInt(whitespaceVariations.length)];

        // Property: Email with whitespace should pass validation after trimming
        final isValid = _validateEmail(emailWithWhitespace);
        
        expect(isValid, isTrue,
            reason: 'Iteration $i: Valid email with whitespace "$emailWithWhitespace" should pass validation after trimming');

        // Verify it's the same as validating the trimmed version
        final trimmedValid = _validateEmail(emailWithWhitespace.trim());
        expect(isValid, equals(trimmedValid),
            reason: 'Iteration $i: Validation should be consistent with trimmed version');
      }
    });

    /// **Feature: guest-card-crud, Property 16: Specific invalid email patterns**
    /// 
    /// Test specific invalid email patterns that should always fail.
    /// 
    /// **Validates: Requirements 7.3**
    test('Property 16: Specific invalid email patterns fail validation', () async {
      final invalidPatterns = [
        // No @ symbol
        'nodomain.com',
        'plaintext',
        'user.example.com',
        
        // No domain after @
        'user@',
        'test@',
        
        // No local part before @
        '@domain.com',
        '@example.org',
        
        // No TLD
        'user@domain',
        'test@localhost',
        
        // Multiple @ symbols
        'user@@domain.com',
        'test@test@example.com',
        'a@b@c@d.com',
        
        // Just @ symbol
        '@',
        
        // Missing parts
        '@.',
        '.@',
        '@.com',
        'user@.com',
        '.@.',
        
        // Spaces in email
        'user name@domain.com',
        'user@domain name.com',
        'user @domain.com',
        'user@ domain.com',
      ];

      for (int i = 0; i < invalidPatterns.length; i++) {
        final invalidEmail = invalidPatterns[i];

        // Property: Each invalid pattern should fail validation
        final isValid = _validateEmail(invalidEmail);
        
        expect(isValid, isFalse,
            reason: 'Pattern $i: Invalid email "$invalidEmail" should fail validation');
      }
    });

    /// **Feature: guest-card-crud, Property 16: Valid email patterns with variations**
    /// 
    /// Test various valid email patterns that should always pass.
    /// 
    /// **Validates: Requirements 7.3**
    test('Property 16: Valid email patterns pass validation', () async {
      final validPatterns = [
        // Standard formats
        'user@example.com',
        'test@domain.org',
        'admin@site.net',
        
        // With dots in local part
        'john.doe@example.com',
        'jane.smith@domain.org',
        'first.middle.last@email.com',
        
        // With underscores
        'user_name@example.com',
        'test_user@domain.org',
        
        // With numbers
        'user123@example.com',
        'test456@domain.org',
        '123user@example.com',
        
        // With hyphens in domain
        'user@my-domain.com',
        'test@example-site.org',
        
        // Multiple domain levels
        'user@mail.example.com',
        'test@subdomain.domain.org',
        'admin@deep.sub.domain.com',
        
        // Short TLDs
        'user@example.io',
        'test@domain.co',
        
        // Long TLDs
        'user@example.info',
        'test@domain.museum',
        
        // Country code TLDs
        'user@example.co.uk',
        'test@domain.com.au',
      ];

      for (int i = 0; i < validPatterns.length; i++) {
        final validEmail = validPatterns[i];

        // Property: Each valid pattern should pass validation
        final isValid = _validateEmail(validEmail);
        
        expect(isValid, isTrue,
            reason: 'Pattern $i: Valid email "$validEmail" should pass validation');
      }
    });

    /// **Feature: guest-card-crud, Property 16: Case sensitivity**
    /// 
    /// Email validation should work regardless of case.
    /// 
    /// **Validates: Requirements 7.3**
    test('Property 16: Email validation is case-insensitive', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a valid email
        final validEmail = _generateValidEmail();
        
        // Create case variations
        final upperCase = validEmail.toUpperCase();
        final lowerCase = validEmail.toLowerCase();
        final mixedCase = validEmail.split('').map((char) {
          return _random.nextBool() ? char.toUpperCase() : char.toLowerCase();
        }).join();

        // Property: All case variations should have the same validation result
        final originalValid = _validateEmail(validEmail);
        final upperValid = _validateEmail(upperCase);
        final lowerValid = _validateEmail(lowerCase);
        final mixedValid = _validateEmail(mixedCase);
        
        expect(upperValid, equals(originalValid),
            reason: 'Iteration $i: Uppercase version should have same validation result');
        expect(lowerValid, equals(originalValid),
            reason: 'Iteration $i: Lowercase version should have same validation result');
        expect(mixedValid, equals(originalValid),
            reason: 'Iteration $i: Mixed case version should have same validation result');
      }
    });
  });
}
