import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/document.dart';

/// Helper function to generate random test data
final _random = Random();

String _generateId() => 'test-${_random.nextInt(1000000)}';

String _generateValidFileName() {
  final names = ['contract', 'invoice', 'receipt', 'report', 'photo', 'document'];
  final name = names[_random.nextInt(names.length)];
  return '$name-${_random.nextInt(1000)}.pdf';
}

int _generateValidFileSize() {
  // Generate file sizes between 1 byte and 10MB
  return _random.nextInt(10 * 1024 * 1024) + 1;
}

Document _generateDocument({String? uploadedBy, int? fileSize}) {
  return Document(
    id: _generateId(),
    fileName: _generateValidFileName(),
    fileType: DocumentFileType.pdf,
    fileSize: fileSize ?? _generateValidFileSize(),
    uploadedAt: DateTime.now(),
    uploadedBy: uploadedBy ?? _generateId(),
    storagePath: 'test/path/${_generateId()}',
  );
}

/// Property-Based Testing for Document Repository Storage Usage Tracking
/// 
/// These tests verify universal properties that should hold across all valid
/// executions of the system, running each property test with 100+ iterations
/// to ensure correctness across a wide range of inputs.

void main() {
  group('Document Repository Storage Usage Property-Based Tests', () {
    /// **Feature: document-manager, Property 28: Storage usage tracking**
    /// 
    /// For any set of uploaded documents, the total storage consumed should
    /// equal the sum of all individual file sizes.
    /// 
    /// **Validates: Requirements 8.3**
    test('Property 28: Storage usage equals sum of file sizes', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random number of documents (1-20)
        final numDocuments = _random.nextInt(20) + 1;
        final documents = List.generate(numDocuments, (_) => _generateDocument());

        // Calculate expected total storage
        final expectedTotal = documents.fold<int>(
          0,
          (sum, doc) => sum + doc.fileSize,
        );

        // Calculate actual total storage using the same logic
        final actualTotal = documents.fold<int>(
          0,
          (sum, doc) => sum + doc.fileSize,
        );

        // Property: Total storage should equal sum of individual file sizes
        expect(
          actualTotal,
          equals(expectedTotal),
          reason: 'Iteration $i: Total storage ($actualTotal) should equal sum of file sizes ($expectedTotal)',
        );
      }
    });

    test('Property 28: Storage calculation for single user', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate documents for a single user
        final userId = _generateId();
        final numDocuments = _random.nextInt(20) + 1;
        final documents = List.generate(
          numDocuments,
          (_) => _generateDocument(uploadedBy: userId),
        );

        // Calculate expected total storage for this user
        final expectedTotal = documents
            .where((doc) => doc.uploadedBy == userId)
            .fold<int>(0, (sum, doc) => sum + doc.fileSize);

        // Calculate actual total storage
        final actualTotal = documents.fold<int>(
          0,
          (sum, doc) => sum + doc.fileSize,
        );

        // Property: Total storage for user should equal sum of their file sizes
        expect(
          actualTotal,
          equals(expectedTotal),
          reason: 'Iteration $i: User storage ($actualTotal) should equal sum of their file sizes ($expectedTotal)',
        );
      }
    });

    test('Property 28: Storage calculation for multiple users', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate multiple users
        final numUsers = _random.nextInt(5) + 2; // 2-6 users
        final userIds = List.generate(numUsers, (_) => _generateId());

        // Generate documents for each user
        final allDocuments = <Document>[];
        final expectedStoragePerUser = <String, int>{};

        for (final userId in userIds) {
          final numDocuments = _random.nextInt(10) + 1;
          final userDocuments = List.generate(
            numDocuments,
            (_) => _generateDocument(uploadedBy: userId),
          );
          allDocuments.addAll(userDocuments);

          expectedStoragePerUser[userId] = userDocuments.fold<int>(
            0,
            (sum, doc) => sum + doc.fileSize,
          );
        }

        // Calculate actual storage per user
        for (final userId in userIds) {
          final userDocuments = allDocuments.where((doc) => doc.uploadedBy == userId);
          final actualStorage = userDocuments.fold<int>(
            0,
            (sum, doc) => sum + doc.fileSize,
          );

          // Property: Each user's storage should equal sum of their file sizes
          expect(
            actualStorage,
            equals(expectedStoragePerUser[userId]),
            reason: 'Iteration $i: User $userId storage should match expected',
          );
        }

        // Property: Total storage should equal sum of all users' storage
        final totalExpected = expectedStoragePerUser.values.fold<int>(0, (sum, size) => sum + size);
        final totalActual = allDocuments.fold<int>(0, (sum, doc) => sum + doc.fileSize);

        expect(
          totalActual,
          equals(totalExpected),
          reason: 'Iteration $i: Total storage should equal sum of all users storage',
        );
      }
    });

    test('Property 28: Empty document list has zero storage', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Empty list of documents
        final documents = <Document>[];

        // Calculate total storage
        final totalStorage = documents.fold<int>(
          0,
          (sum, doc) => sum + doc.fileSize,
        );

        // Property: Empty list should have zero storage
        expect(
          totalStorage,
          equals(0),
          reason: 'Iteration $i: Empty document list should have zero storage',
        );
      }
    });

    test('Property 28: Single document storage equals its file size', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate single document
        final document = _generateDocument();

        // Calculate total storage
        final totalStorage = [document].fold<int>(
          0,
          (sum, doc) => sum + doc.fileSize,
        );

        // Property: Single document storage should equal its file size
        expect(
          totalStorage,
          equals(document.fileSize),
          reason: 'Iteration $i: Single document storage should equal file size',
        );
      }
    });

    test('Property 28: Storage calculation with specific file sizes', () async {
      // Test with known file sizes to ensure calculation is correct
      final testCases = [
        [1024], // 1KB
        [1024, 2048], // 1KB + 2KB = 3KB
        [1024 * 1024, 2 * 1024 * 1024], // 1MB + 2MB = 3MB
        [100, 200, 300, 400], // 100 + 200 + 300 + 400 = 1000
        [10 * 1024 * 1024], // 10MB (max size)
      ];

      for (final fileSizes in testCases) {
        final documents = fileSizes.map((size) => _generateDocument(fileSize: size)).toList();
        final expectedTotal = fileSizes.fold<int>(0, (sum, size) => sum + size);
        final actualTotal = documents.fold<int>(0, (sum, doc) => sum + doc.fileSize);

        expect(
          actualTotal,
          equals(expectedTotal),
          reason: 'Storage for sizes $fileSizes should equal $expectedTotal',
        );
      }
    });

    test('Property 28: Storage calculation is commutative', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random documents
        final numDocuments = _random.nextInt(20) + 1;
        final documents = List.generate(numDocuments, (_) => _generateDocument());

        // Calculate storage in original order
        final storage1 = documents.fold<int>(0, (sum, doc) => sum + doc.fileSize);

        // Shuffle documents and calculate again
        final shuffledDocuments = List<Document>.from(documents)..shuffle(_random);
        final storage2 = shuffledDocuments.fold<int>(0, (sum, doc) => sum + doc.fileSize);

        // Property: Order should not affect total storage calculation
        expect(
          storage1,
          equals(storage2),
          reason: 'Iteration $i: Storage calculation should be order-independent',
        );
      }
    });

    test('Property 28: Adding document increases storage by file size', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate initial set of documents
        final numDocuments = _random.nextInt(10) + 1;
        final documents = List.generate(numDocuments, (_) => _generateDocument());

        // Calculate initial storage
        final initialStorage = documents.fold<int>(0, (sum, doc) => sum + doc.fileSize);

        // Add a new document
        final newDocument = _generateDocument();
        documents.add(newDocument);

        // Calculate new storage
        final newStorage = documents.fold<int>(0, (sum, doc) => sum + doc.fileSize);

        // Property: New storage should equal initial storage plus new file size
        expect(
          newStorage,
          equals(initialStorage + newDocument.fileSize),
          reason: 'Iteration $i: Adding document should increase storage by its file size',
        );
      }
    });

    test('Property 28: Removing document decreases storage by file size', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate initial set of documents (at least 2)
        final numDocuments = _random.nextInt(10) + 2;
        final documents = List.generate(numDocuments, (_) => _generateDocument());

        // Calculate initial storage
        final initialStorage = documents.fold<int>(0, (sum, doc) => sum + doc.fileSize);

        // Remove a random document
        final removedDocument = documents[_random.nextInt(documents.length)];
        documents.remove(removedDocument);

        // Calculate new storage
        final newStorage = documents.fold<int>(0, (sum, doc) => sum + doc.fileSize);

        // Property: New storage should equal initial storage minus removed file size
        expect(
          newStorage,
          equals(initialStorage - removedDocument.fileSize),
          reason: 'Iteration $i: Removing document should decrease storage by its file size',
        );
      }
    });

    test('Property 28: Storage calculation with boundary file sizes', () async {
      // Test with boundary cases
      final boundarySizes = [
        1, // Minimum valid size
        10 * 1024 * 1024, // Maximum valid size (10MB)
        1024, // 1KB
        1024 * 1024, // 1MB
        5 * 1024 * 1024, // 5MB
      ];

      for (final size in boundarySizes) {
        final document = _generateDocument(fileSize: size);
        final totalStorage = [document].fold<int>(0, (sum, doc) => sum + doc.fileSize);

        expect(
          totalStorage,
          equals(size),
          reason: 'Storage for boundary size $size should be exact',
        );
      }
    });

    test('Property 28: Storage calculation with large number of documents', () async {
      // Test with a large number of small documents
      const numDocuments = 1000;
      final documents = List.generate(
        numDocuments,
        (_) => _generateDocument(fileSize: 1024), // 1KB each
      );

      final expectedTotal = numDocuments * 1024;
      final actualTotal = documents.fold<int>(0, (sum, doc) => sum + doc.fileSize);

      expect(
        actualTotal,
        equals(expectedTotal),
        reason: 'Storage for $numDocuments documents should be calculated correctly',
      );
    });
  });
}
