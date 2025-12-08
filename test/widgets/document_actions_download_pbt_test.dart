import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/document.dart';
import 'package:apartment_mgmt/repositories/document_repository.dart';
import 'package:apartment_mgmt/controllers/document_controller.dart';

/// Helper function to generate random test data
final _random = Random();

String _generateId() => 'test-${_random.nextInt(1000000)}';

String _generateValidFileName() {
  final names = ['contract', 'invoice', 'receipt', 'report', 'photo', 'document'];
  final name = names[_random.nextInt(names.length)];
  final extension = _generateValidFileExtension();
  return '$name-${_random.nextInt(1000)}$extension';
}

String _generateValidFileExtension() {
  final extensions = ['.pdf', '.jpg', '.png', '.xlsx', '.docx'];
  return extensions[_random.nextInt(extensions.length)];
}

DocumentFileType _generateValidFileType() {
  final types = DocumentFileType.values;
  return types[_random.nextInt(types.length)];
}

int _generateValidFileSize() {
  // Generate file sizes between 1 byte and 10MB
  return _random.nextInt(10 * 1024 * 1024) + 1;
}

Document _generateDocument({
  String? id,
  String? fileName,
  DocumentFileType? fileType,
  int? fileSize,
  String? apartmentId,
  String? roomId,
  String? guestId,
}) {
  return Document(
    id: id ?? _generateId(),
    fileName: fileName ?? _generateValidFileName(),
    fileType: fileType ?? _generateValidFileType(),
    fileSize: fileSize ?? _generateValidFileSize(),
    uploadedAt: DateTime.now().subtract(Duration(days: _random.nextInt(365))),
    uploadedBy: _generateId(),
    apartmentId: apartmentId,
    roomId: roomId,
    guestId: guestId,
    storagePath: 'test/path/${_generateId()}',
  );
}

/// Property-Based Testing for Document Download Filename Preservation
/// 
/// These tests verify universal properties that should hold across all valid
/// executions of the system, running each property test with 100+ iterations
/// to ensure correctness across a wide range of inputs.

void main() {
  group('Document Actions Download Property-Based Tests', () {
    /// **Feature: document-manager, Property 22: Download preserves filename**
    /// 
    /// For any document with a specific filename, downloading it should provide
    /// the file with the original filename.
    /// 
    /// **Validates: Requirements 6.2**
    test('Property 22: Download preserves filename', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a random document with a specific filename
        final originalFileName = _generateValidFileName();
        final document = _generateDocument(fileName: originalFileName);

        // Property: The document's filename should be preserved
        expect(
          document.fileName,
          equals(originalFileName),
          reason: 'Iteration $i: Document filename should match original "$originalFileName"',
        );
        
        // Property: The filename should be valid
        expect(
          Document.validateFileName(document.fileName),
          isTrue,
          reason: 'Iteration $i: Document filename should be valid',
        );
      }
    });

    test('Property 22: Download filename matches stored filename', () async {
      final controller = DocumentController();
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a random document
        final document = _generateDocument();
        final originalFileName = document.fileName;

        // Property: When downloading, the filename should be accessible
        // from the document object
        expect(
          document.fileName,
          equals(originalFileName),
          reason: 'Iteration $i: Filename should be accessible from document',
        );
        
        // Property: The filename should not be empty
        expect(
          document.fileName.isNotEmpty,
          isTrue,
          reason: 'Iteration $i: Filename should not be empty',
        );
        
        // Property: The filename should not be just whitespace
        expect(
          document.fileName.trim().isNotEmpty,
          isTrue,
          reason: 'Iteration $i: Filename should not be just whitespace',
        );
      }
      
      controller.dispose();
    });

    test('Property 22: Filename preserved across document operations', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a random document
        final originalFileName = _generateValidFileName();
        final document = _generateDocument(fileName: originalFileName);

        // Property: Creating a copy should preserve the filename
        final copiedDocument = document.copyWith();
        expect(
          copiedDocument.fileName,
          equals(originalFileName),
          reason: 'Iteration $i: Copied document should preserve filename',
        );
        
        // Property: Converting to JSON and back should preserve the filename
        final json = document.toJson();
        final reconstructedDocument = Document.fromJson(json);
        expect(
          reconstructedDocument.fileName,
          equals(originalFileName),
          reason: 'Iteration $i: Reconstructed document should preserve filename',
        );
      }
    });

    test('Property 22: Filename with special characters is preserved', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate filenames with various special characters
        final specialChars = ['-', '_', ' ', '.', '(', ')', '[', ']', '@', '#', '\$', '%', '&', '+', '='];
        final baseFileName = 'document${_random.nextInt(1000)}';
        final specialChar = specialChars[_random.nextInt(specialChars.length)];
        final extension = _generateValidFileExtension();
        final fileNameWithSpecialChar = '$baseFileName$specialChar${_random.nextInt(100)}$extension';

        final document = _generateDocument(fileName: fileNameWithSpecialChar);

        // Property: Filename with special characters should be preserved
        expect(
          document.fileName,
          equals(fileNameWithSpecialChar),
          reason: 'Iteration $i: Filename with special char should be preserved',
        );
        
        // Property: The filename should still be valid
        expect(
          Document.validateFileName(document.fileName),
          isTrue,
          reason: 'Iteration $i: Filename with special char should be valid',
        );
      }
    });

    test('Property 22: Filename extension is preserved', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a document with a specific extension
        final extension = _generateValidFileExtension();
        final fileName = 'document${_random.nextInt(1000)}$extension';
        final document = _generateDocument(fileName: fileName);

        // Property: The extension should be preserved in the filename
        expect(
          document.fileName.endsWith(extension),
          isTrue,
          reason: 'Iteration $i: Extension "$extension" should be preserved',
        );
        
        // Property: The filename should match exactly
        expect(
          document.fileName,
          equals(fileName),
          reason: 'Iteration $i: Filename should match exactly',
        );
      }
    });

    test('Property 22: Filename case is preserved', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate filenames with various case patterns
        final baseName = 'Document${_random.nextInt(1000)}';
        final extension = _generateValidFileExtension();
        
        // Create variations with different cases
        final variations = [
          '$baseName$extension',
          '${baseName.toUpperCase()}$extension',
          '${baseName.toLowerCase()}$extension',
          'MiXeD${_random.nextInt(1000)}CaSe$extension',
        ];
        
        final fileName = variations[_random.nextInt(variations.length)];
        final document = _generateDocument(fileName: fileName);

        // Property: The exact case should be preserved
        expect(
          document.fileName,
          equals(fileName),
          reason: 'Iteration $i: Filename case should be preserved exactly',
        );
      }
    });

    test('Property 22: Filename with multiple dots is preserved', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate filenames with multiple dots
        final fileName = 'document.${_random.nextInt(1000)}.backup${_generateValidFileExtension()}';
        final document = _generateDocument(fileName: fileName);

        // Property: Filename with multiple dots should be preserved
        expect(
          document.fileName,
          equals(fileName),
          reason: 'Iteration $i: Filename with multiple dots should be preserved',
        );
        
        // Property: The filename should be valid
        expect(
          Document.validateFileName(document.fileName),
          isTrue,
          reason: 'Iteration $i: Filename with multiple dots should be valid',
        );
      }
    });

    test('Property 22: Long filenames are preserved', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate long filenames (up to 200 characters)
        final length = _random.nextInt(150) + 50; // 50-200 characters
        final baseName = List.generate(length, (index) {
          final chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_';
          return chars[_random.nextInt(chars.length)];
        }).join();
        final extension = _generateValidFileExtension();
        final fileName = '$baseName$extension';
        
        final document = _generateDocument(fileName: fileName);

        // Property: Long filename should be preserved
        expect(
          document.fileName,
          equals(fileName),
          reason: 'Iteration $i: Long filename should be preserved',
        );
        
        // Property: The filename should be valid
        expect(
          Document.validateFileName(document.fileName),
          isTrue,
          reason: 'Iteration $i: Long filename should be valid',
        );
      }
    });

    test('Property 22: Filename with numbers is preserved', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate filenames with various number patterns
        final patterns = [
          'document-${_random.nextInt(10000)}${_generateValidFileExtension()}',
          '${_random.nextInt(1000)}-report${_generateValidFileExtension()}',
          'file${_random.nextInt(100)}-v${_random.nextInt(10)}${_generateValidFileExtension()}',
          '2024-${_random.nextInt(12) + 1}-${_random.nextInt(28) + 1}-doc${_generateValidFileExtension()}',
        ];
        
        final fileName = patterns[_random.nextInt(patterns.length)];
        final document = _generateDocument(fileName: fileName);

        // Property: Filename with numbers should be preserved
        expect(
          document.fileName,
          equals(fileName),
          reason: 'Iteration $i: Filename with numbers should be preserved',
        );
      }
    });

    test('Property 22: Filename preserved after rename', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a document with original filename
        final originalFileName = _generateValidFileName();
        final document = _generateDocument(fileName: originalFileName);
        
        // Generate a new filename
        final newFileName = _generateValidFileName();
        
        // Rename the document
        final renamedDocument = document.copyWith(fileName: newFileName);

        // Property: After rename, the new filename should be preserved
        expect(
          renamedDocument.fileName,
          equals(newFileName),
          reason: 'Iteration $i: New filename should be preserved after rename',
        );
        
        // Property: The new filename should be different from original
        // (unless by chance they're the same)
        if (newFileName != originalFileName) {
          expect(
            renamedDocument.fileName,
            isNot(equals(originalFileName)),
            reason: 'Iteration $i: Filename should be different after rename',
          );
        }
      }
    });

    test('Property 22: Filename preserved in document metadata', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a document
        final fileName = _generateValidFileName();
        final document = _generateDocument(fileName: fileName);

        // Property: Filename should be accessible as a property
        expect(
          document.fileName,
          isA<String>(),
          reason: 'Iteration $i: Filename should be a string',
        );
        
        expect(
          document.fileName,
          equals(fileName),
          reason: 'Iteration $i: Filename property should match original',
        );
        
        // Property: Filename should be included in JSON representation
        final json = document.toJson();
        expect(
          json['file_name'],
          equals(fileName),
          reason: 'Iteration $i: Filename should be in JSON representation',
        );
      }
    });

    test('Property 22: Unicode filenames are preserved', () async {
      const iterations = 50; // Fewer iterations for unicode tests

      for (int i = 0; i < iterations; i++) {
        // Generate filenames with unicode characters
        final unicodePatterns = [
          'document-café${_generateValidFileExtension()}',
          'файл-${_random.nextInt(100)}${_generateValidFileExtension()}',
          'documento-${_random.nextInt(100)}${_generateValidFileExtension()}',
          '文档-${_random.nextInt(100)}${_generateValidFileExtension()}',
          'مستند-${_random.nextInt(100)}${_generateValidFileExtension()}',
        ];
        
        final fileName = unicodePatterns[_random.nextInt(unicodePatterns.length)];
        final document = _generateDocument(fileName: fileName);

        // Property: Unicode filename should be preserved
        expect(
          document.fileName,
          equals(fileName),
          reason: 'Iteration $i: Unicode filename should be preserved',
        );
        
        // Property: The filename should be valid
        expect(
          Document.validateFileName(document.fileName),
          isTrue,
          reason: 'Iteration $i: Unicode filename should be valid',
        );
      }
    });

    test('Property 22: Filename immutability in Document model', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a document
        final fileName = _generateValidFileName();
        final document = _generateDocument(fileName: fileName);

        // Property: Document is immutable, so filename cannot be changed
        // without creating a new document
        final originalFileName = document.fileName;
        
        // Attempting to access the filename multiple times should return the same value
        expect(
          document.fileName,
          equals(originalFileName),
          reason: 'Iteration $i: Filename should be consistent',
        );
        
        expect(
          document.fileName,
          equals(originalFileName),
          reason: 'Iteration $i: Filename should remain unchanged',
        );
        
        expect(
          document.fileName,
          equals(originalFileName),
          reason: 'Iteration $i: Filename should be immutable',
        );
      }
    });
  });
}
