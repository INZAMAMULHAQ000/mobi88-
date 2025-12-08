import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/document.dart';
import 'package:apartment_mgmt/repositories/document_repository.dart';

/// Helper function to generate random test data
final _random = Random();

String _generateId() => 'test-${_random.nextInt(1000000)}';

String _generateValidFileName() {
  final names = ['contract', 'invoice', 'receipt', 'report', 'photo', 'document'];
  final name = names[_random.nextInt(names.length)];
  return '$name-${_random.nextInt(1000)}';
}

String _generateValidFileType() {
  final types = ['pdf', 'jpg', 'png', 'xlsx', 'docx', 'jpeg', 'xls', 'doc'];
  return types[_random.nextInt(types.length)];
}

String _generateInvalidFileType() {
  final invalidTypes = [
    'exe', 'bat', 'sh', 'zip', 'rar', 'tar', 'gz',
    'mp3', 'mp4', 'avi', 'mov', 'mkv',
    'txt', 'csv', 'json', 'xml', 'html',
    'js', 'py', 'java', 'cpp', 'c',
    'dmg', 'iso', 'img',
    'application/x-executable',
    'application/zip',
    'video/mp4',
    'audio/mpeg',
    'text/plain',
  ];
  return invalidTypes[_random.nextInt(invalidTypes.length)];
}

Uint8List _generateFileBytes(int size) {
  return Uint8List.fromList(List.generate(size, (index) => _random.nextInt(256)));
}

int _generateValidFileSize() {
  // Generate file sizes between 1 byte and 10MB
  return _random.nextInt(10 * 1024 * 1024) + 1;
}

int _generateInvalidFileSize() {
  // Generate file sizes over 10MB
  return 10 * 1024 * 1024 + _random.nextInt(100 * 1024 * 1024) + 1;
}

String _generateEmptyOrWhitespaceFileName() {
  final options = [
    '',
    ' ',
    '  ',
    '\t',
    '\n',
    '   \t  ',
    '\n\n',
  ];
  return options[_random.nextInt(options.length)];
}

/// Property-Based Testing for Document Repository Validation
/// 
/// These tests verify universal properties that should hold across all valid
/// executions of the system, running each property test with 100+ iterations
/// to ensure correctness across a wide range of inputs.

void main() {
  group('Document Repository Validation Property-Based Tests', () {
    /// **Feature: document-manager, Property 3: Invalid file types are rejected**
    /// 
    /// For any file with an unsupported file type, the upload operation should
    /// be rejected with an error.
    /// 
    /// **Validates: Requirements 1.3**
    test('Property 3: Invalid file types are rejected', () async {
      final repository = DocumentRepository();
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random invalid file type
        final invalidFileType = _generateInvalidFileType();
        final fileName = '${_generateValidFileName()}.$invalidFileType';
        final fileBytes = _generateFileBytes(_generateValidFileSize());

        // Property: Upload with invalid file type should throw an exception
        expect(
          () async => await repository.uploadDocument(
            fileBytes: fileBytes,
            fileName: fileName,
            fileType: invalidFileType,
          ),
          throwsA(isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Unsupported file type'),
          )),
          reason: 'Iteration $i: Invalid file type "$invalidFileType" should be rejected',
        );

        // Also test that the validation method itself returns false
        expect(
          Document.validateFileType(invalidFileType),
          isFalse,
          reason: 'Iteration $i: validateFileType should return false for "$invalidFileType"',
        );
      }
    });

    test('Property 3: Valid file types are accepted', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random valid file type
        final validFileType = _generateValidFileType();

        // Property: Valid file types should pass validation
        expect(
          Document.validateFileType(validFileType),
          isTrue,
          reason: 'Iteration $i: validateFileType should return true for "$validFileType"',
        );
      }
    });

    test('Property 3: All DocumentFileType enum values are valid', () async {
      // Property: Every file type in the enum should be considered valid
      for (final fileType in DocumentFileType.values) {
        // Test the enum's dbValue
        expect(
          Document.validateFileType(fileType.dbValue),
          isTrue,
          reason: 'FileType ${fileType.label} dbValue should be valid',
        );

        // Test the enum's extension
        expect(
          Document.validateFileType(fileType.extension.substring(1)), // Remove leading dot
          isTrue,
          reason: 'FileType ${fileType.label} extension should be valid',
        );

        // Test all mime types
        for (final mimeType in fileType.mimeTypes) {
          expect(
            Document.validateFileType(mimeType),
            isTrue,
            reason: 'FileType ${fileType.label} mime type "$mimeType" should be valid',
          );
        }
      }
    });

    test('Property 3: Case insensitivity for file types', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final validFileType = _generateValidFileType();
        
        // Property: File type validation should be case-insensitive
        expect(
          Document.validateFileType(validFileType.toUpperCase()),
          isTrue,
          reason: 'Iteration $i: Uppercase "$validFileType" should be valid',
        );

        expect(
          Document.validateFileType(validFileType.toLowerCase()),
          isTrue,
          reason: 'Iteration $i: Lowercase "$validFileType" should be valid',
        );

        // Mixed case
        final mixedCase = validFileType.split('').map((char) {
          return _random.nextBool() ? char.toUpperCase() : char.toLowerCase();
        }).join();

        expect(
          Document.validateFileType(mixedCase),
          isTrue,
          reason: 'Iteration $i: Mixed case "$mixedCase" should be valid',
        );
      }
    });

    /// **Feature: document-manager, Property 27: File size validation**
    /// 
    /// For any file with size exceeding 10MB, the upload should be rejected
    /// with an error message.
    /// 
    /// **Validates: Requirements 8.1**
    test('Property 27: File size validation - files over 10MB are rejected', () async {
      final repository = DocumentRepository();
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random file size over 10MB
        final invalidFileSize = _generateInvalidFileSize();
        final fileName = '${_generateValidFileName()}.pdf';
        final fileBytes = _generateFileBytes(invalidFileSize);
        final validFileType = 'pdf';

        // Property: Upload with file size over 10MB should throw an exception
        expect(
          () async => await repository.uploadDocument(
            fileBytes: fileBytes,
            fileName: fileName,
            fileType: validFileType,
          ),
          throwsA(isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('exceeds the 10MB limit'),
          )),
          reason: 'Iteration $i: File size $invalidFileSize bytes (>${10 * 1024 * 1024}) should be rejected',
        );

        // Also test that the validation method itself returns false
        expect(
          Document.validateFileSize(invalidFileSize),
          isFalse,
          reason: 'Iteration $i: validateFileSize should return false for $invalidFileSize bytes',
        );
      }
    });

    test('Property 27: File size validation - files under 10MB are accepted', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random valid file size (under 10MB)
        final validFileSize = _generateValidFileSize();

        // Property: Valid file sizes should pass validation
        expect(
          Document.validateFileSize(validFileSize),
          isTrue,
          reason: 'Iteration $i: validateFileSize should return true for $validFileSize bytes',
        );
      }
    });

    test('Property 27: File size validation - boundary cases', () async {
      const maxSizeBytes = 10 * 1024 * 1024; // 10MB

      // Property: Exactly 10MB should be accepted
      expect(
        Document.validateFileSize(maxSizeBytes),
        isTrue,
        reason: 'Exactly 10MB should be valid',
      );

      // Property: 10MB + 1 byte should be rejected
      expect(
        Document.validateFileSize(maxSizeBytes + 1),
        isFalse,
        reason: '10MB + 1 byte should be invalid',
      );

      // Property: 1 byte should be accepted
      expect(
        Document.validateFileSize(1),
        isTrue,
        reason: '1 byte should be valid',
      );

      // Property: 0 bytes should be rejected
      expect(
        Document.validateFileSize(0),
        isFalse,
        reason: '0 bytes should be invalid',
      );

      // Property: Negative size should be rejected
      expect(
        Document.validateFileSize(-1),
        isFalse,
        reason: 'Negative size should be invalid',
      );
    });

    test('Property 27: File size validation - common file sizes', () async {
      // Test common file sizes to ensure they're all valid
      final commonSizes = [
        1024, // 1KB
        10 * 1024, // 10KB
        100 * 1024, // 100KB
        1024 * 1024, // 1MB
        5 * 1024 * 1024, // 5MB
        9 * 1024 * 1024, // 9MB
        10 * 1024 * 1024, // 10MB (max)
      ];

      for (final size in commonSizes) {
        expect(
          Document.validateFileSize(size),
          isTrue,
          reason: 'Common file size $size bytes should be valid',
        );
      }

      // Test sizes just over the limit
      final oversizedSizes = [
        10 * 1024 * 1024 + 1, // 10MB + 1 byte
        11 * 1024 * 1024, // 11MB
        50 * 1024 * 1024, // 50MB
        100 * 1024 * 1024, // 100MB
      ];

      for (final size in oversizedSizes) {
        expect(
          Document.validateFileSize(size),
          isFalse,
          reason: 'Oversized file $size bytes should be invalid',
        );
      }
    });

    /// **Feature: document-manager, Property 10: Empty names are rejected**
    /// 
    /// For any document, attempting to rename it with an empty string or
    /// whitespace-only string should be rejected and the original filename preserved.
    /// 
    /// **Validates: Requirements 3.3**
    test('Property 10: Empty names are rejected', () async {
      final repository = DocumentRepository();
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random empty or whitespace-only filename
        final invalidFileName = _generateEmptyOrWhitespaceFileName();
        final fileBytes = _generateFileBytes(_generateValidFileSize());
        final validFileType = _generateValidFileType();

        // Property: Upload with empty/whitespace filename should throw an exception
        expect(
          () async => await repository.uploadDocument(
            fileBytes: fileBytes,
            fileName: invalidFileName,
            fileType: validFileType,
          ),
          throwsA(isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Invalid file name'),
          )),
          reason: 'Iteration $i: Empty/whitespace filename should be rejected',
        );

        // Also test that the validation method itself returns false
        expect(
          Document.validateFileName(invalidFileName),
          isFalse,
          reason: 'Iteration $i: validateFileName should return false for empty/whitespace',
        );
      }
    });

    test('Property 10: Valid filenames are accepted', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random valid filename
        final validFileName = _generateValidFileName();

        // Property: Valid filenames should pass validation
        expect(
          Document.validateFileName(validFileName),
          isTrue,
          reason: 'Iteration $i: validateFileName should return true for "$validFileName"',
        );
      }
    });

    test('Property 10: Filenames with leading/trailing whitespace are handled', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate filename with leading/trailing whitespace
        final baseFileName = _generateValidFileName();
        final whitespaceOptions = [
          ' $baseFileName',
          '$baseFileName ',
          ' $baseFileName ',
          '  $baseFileName  ',
          '\t$baseFileName',
          '$baseFileName\t',
        ];
        final fileNameWithWhitespace = whitespaceOptions[_random.nextInt(whitespaceOptions.length)];

        // Property: Filenames with leading/trailing whitespace should still be valid
        // because trim() is applied during validation
        expect(
          Document.validateFileName(fileNameWithWhitespace),
          isTrue,
          reason: 'Iteration $i: Filename with whitespace "$fileNameWithWhitespace" should be valid after trim',
        );
      }
    });

    test('Property 10: Special characters in filenames', () async {
      // Test filenames with various special characters
      final specialCharFilenames = [
        'file-name.pdf',
        'file_name.pdf',
        'file name.pdf',
        'file.name.pdf',
        'file(1).pdf',
        'file[1].pdf',
        'file{1}.pdf',
        'file@home.pdf',
        'file#1.pdf',
        'file\$1.pdf',
        'file%1.pdf',
        'file&co.pdf',
        'file+more.pdf',
        'file=equal.pdf',
      ];

      for (final filename in specialCharFilenames) {
        // Property: Filenames with special characters should be valid
        // as long as they're not empty after trimming
        expect(
          Document.validateFileName(filename),
          isTrue,
          reason: 'Filename with special characters "$filename" should be valid',
        );
      }
    });

    test('Property 10: Rename operation with empty name is rejected', () async {
      final repository = DocumentRepository();
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Create a document with valid name
        final originalDocument = Document(
          id: _generateId(),
          fileName: _generateValidFileName(),
          fileType: DocumentFileType.pdf,
          fileSize: _generateValidFileSize(),
          uploadedAt: DateTime.now(),
          uploadedBy: _generateId(),
          storagePath: 'test/path',
        );

        // Try to rename with empty/whitespace name
        final invalidNewName = _generateEmptyOrWhitespaceFileName();
        final updatedDocument = originalDocument.copyWith(fileName: invalidNewName);

        // Property: Update with empty filename should throw an exception
        expect(
          () async => await repository.updateDocument(updatedDocument),
          throwsA(isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Invalid file name'),
          )),
          reason: 'Iteration $i: Rename to empty/whitespace name should be rejected',
        );
      }
    });

    test('Property 10: Only whitespace variations are rejected', () async {
      // Test various whitespace-only strings
      final whitespaceOnlyStrings = [
        '',
        ' ',
        '  ',
        '   ',
        '\t',
        '\n',
        '\r',
        ' \t ',
        ' \n ',
        '\t\t',
        '\n\n',
        '     \t     ',
      ];

      for (final whitespaceString in whitespaceOnlyStrings) {
        expect(
          Document.validateFileName(whitespaceString),
          isFalse,
          reason: 'Whitespace-only string should be invalid',
        );
      }
    });
  });
}
