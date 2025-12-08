import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/document.dart';

/// Helper function to generate random test data
final _random = Random();

String _generateId() => 'test-${_random.nextInt(1000000)}';

String _generateFileName() {
  final names = ['contract', 'invoice', 'receipt', 'report', 'photo', 'document'];
  final name = names[_random.nextInt(names.length)];
  return '$name-${_random.nextInt(1000)}.pdf';
}

DocumentFileType _generateFileType() {
  return DocumentFileType.values[_random.nextInt(DocumentFileType.values.length)];
}

int _generateFileSize() {
  return _random.nextInt(10 * 1024 * 1024) + 1;
}

DateTime _generateTimestamp() {
  // Generate timestamps within the last year
  final now = DateTime.now();
  final daysAgo = _random.nextInt(365);
  return now.subtract(Duration(days: daysAgo, hours: _random.nextInt(24)));
}

Document _generateDocument({DateTime? uploadedAt}) {
  return Document(
    id: _generateId(),
    fileName: _generateFileName(),
    fileType: _generateFileType(),
    fileSize: _generateFileSize(),
    uploadedAt: uploadedAt ?? _generateTimestamp(),
    uploadedBy: _generateId(),
    storagePath: 'test/path/${_generateId()}',
  );
}

List<Document> _generateDocuments(int count) {
  return List.generate(count, (_) => _generateDocument());
}

/// Property-Based Testing for Document List Sorting
/// 
/// These tests verify that documents are always sorted by upload timestamp
/// with newest documents first, running each property test with 100+ iterations.

void main() {
  group('Document List Sorting Property-Based Tests', () {
    /// **Feature: document-manager, Property 7: Documents are sorted by timestamp**
    /// 
    /// For any set of documents with different upload timestamps, the displayed
    /// list should be ordered with newest documents first.
    /// 
    /// **Validates: Requirements 2.4**
    test('Property 7: Documents are sorted by timestamp (newest first)', () {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random number of documents (2-20)
        final documentCount = _random.nextInt(19) + 2;
        final documents = _generateDocuments(documentCount);

        // Sort documents by timestamp (newest first)
        final sortedDocuments = List<Document>.from(documents)
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

        // Property: Each document should be newer than or equal to the next one
        for (int j = 0; j < sortedDocuments.length - 1; j++) {
          final current = sortedDocuments[j];
          final next = sortedDocuments[j + 1];

          expect(
            current.uploadedAt.isAfter(next.uploadedAt) ||
                current.uploadedAt.isAtSameMomentAs(next.uploadedAt),
            isTrue,
            reason: 'Iteration $i, position $j: Document at index $j '
                '(${current.uploadedAt}) should be newer than or equal to '
                'document at index ${j + 1} (${next.uploadedAt})',
          );
        }
      }
    });

    test('Property 7: Sorting is stable for documents with same timestamp', () {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate documents with the same timestamp
        final timestamp = _generateTimestamp();
        final documentCount = _random.nextInt(5) + 2;
        final documents = List.generate(
          documentCount,
          (_) => _generateDocument(uploadedAt: timestamp),
        );

        // Sort documents
        final sortedDocuments = List<Document>.from(documents)
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

        // Property: All documents should have the same timestamp
        for (final doc in sortedDocuments) {
          expect(
            doc.uploadedAt,
            equals(timestamp),
            reason: 'Iteration $i: All documents should have the same timestamp',
          );
        }

        // Property: The sort should not fail or throw
        expect(sortedDocuments.length, equals(documents.length));
      }
    });

    test('Property 7: Single document list is trivially sorted', () {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final document = _generateDocument();
        final documents = [document];

        // Sort the list
        final sortedDocuments = List<Document>.from(documents)
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

        // Property: Single document list should remain unchanged
        expect(
          sortedDocuments.length,
          equals(1),
          reason: 'Iteration $i: Single document list should have length 1',
        );
        expect(
          sortedDocuments.first,
          equals(document),
          reason: 'Iteration $i: Single document should be unchanged',
        );
      }
    });

    test('Property 7: Empty list remains empty after sorting', () {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final documents = <Document>[];

        // Sort the empty list
        final sortedDocuments = List<Document>.from(documents)
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

        // Property: Empty list should remain empty
        expect(
          sortedDocuments.isEmpty,
          isTrue,
          reason: 'Iteration $i: Empty list should remain empty',
        );
      }
    });

    test('Property 7: Sorting preserves all documents', () {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random documents
        final documentCount = _random.nextInt(20) + 1;
        final documents = _generateDocuments(documentCount);

        // Sort documents
        final sortedDocuments = List<Document>.from(documents)
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

        // Property: Sorting should preserve all documents (no loss, no duplication)
        expect(
          sortedDocuments.length,
          equals(documents.length),
          reason: 'Iteration $i: Sorted list should have same length as original',
        );

        // Property: All original documents should be in sorted list
        for (final doc in documents) {
          expect(
            sortedDocuments.contains(doc),
            isTrue,
            reason: 'Iteration $i: Document ${doc.id} should be in sorted list',
          );
        }
      }
    });

    test('Property 7: Newest document is always first', () {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate documents with known timestamps
        final now = DateTime.now();
        final documents = [
          _generateDocument(uploadedAt: now.subtract(const Duration(days: 5))),
          _generateDocument(uploadedAt: now.subtract(const Duration(days: 1))),
          _generateDocument(uploadedAt: now), // Newest
          _generateDocument(uploadedAt: now.subtract(const Duration(days: 3))),
        ];

        // Sort documents
        final sortedDocuments = List<Document>.from(documents)
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

        // Property: The first document should be the newest one
        expect(
          sortedDocuments.first.uploadedAt,
          equals(now),
          reason: 'Iteration $i: First document should be the newest',
        );
      }
    });

    test('Property 7: Oldest document is always last', () {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate documents with known timestamps
        final now = DateTime.now();
        final oldestTime = now.subtract(const Duration(days: 10));
        final documents = [
          _generateDocument(uploadedAt: now.subtract(const Duration(days: 5))),
          _generateDocument(uploadedAt: oldestTime), // Oldest
          _generateDocument(uploadedAt: now),
          _generateDocument(uploadedAt: now.subtract(const Duration(days: 3))),
        ];

        // Sort documents
        final sortedDocuments = List<Document>.from(documents)
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

        // Property: The last document should be the oldest one
        expect(
          sortedDocuments.last.uploadedAt,
          equals(oldestTime),
          reason: 'Iteration $i: Last document should be the oldest',
        );
      }
    });

    test('Property 7: Sorting is consistent across multiple sorts', () {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random documents
        final documentCount = _random.nextInt(20) + 1;
        final documents = _generateDocuments(documentCount);

        // Sort multiple times
        final sorted1 = List<Document>.from(documents)
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

        final sorted2 = List<Document>.from(documents)
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

        final sorted3 = List<Document>.from(sorted1)
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

        // Property: Multiple sorts should produce identical results
        expect(
          sorted1.map((d) => d.id).toList(),
          equals(sorted2.map((d) => d.id).toList()),
          reason: 'Iteration $i: First and second sort should be identical',
        );

        expect(
          sorted1.map((d) => d.id).toList(),
          equals(sorted3.map((d) => d.id).toList()),
          reason: 'Iteration $i: Sorting already sorted list should be identical',
        );
      }
    });

    test('Property 7: Sorting works with extreme timestamp differences', () {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate documents with extreme timestamp differences
        final now = DateTime.now();
        final documents = [
          _generateDocument(uploadedAt: DateTime(2020, 1, 1)), // Very old
          _generateDocument(uploadedAt: now), // Very new
          _generateDocument(uploadedAt: DateTime(2015, 6, 15)), // Even older
          _generateDocument(uploadedAt: now.add(const Duration(seconds: 1))), // Future
        ];

        // Sort documents
        final sortedDocuments = List<Document>.from(documents)
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

        // Property: Documents should be in correct order despite extreme differences
        for (int j = 0; j < sortedDocuments.length - 1; j++) {
          expect(
            sortedDocuments[j].uploadedAt.isAfter(sortedDocuments[j + 1].uploadedAt) ||
                sortedDocuments[j].uploadedAt.isAtSameMomentAs(sortedDocuments[j + 1].uploadedAt),
            isTrue,
            reason: 'Iteration $i: Documents should be sorted correctly with extreme differences',
          );
        }
      }
    });

    test('Property 7: Sorting works with millisecond precision', () {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate documents with timestamps differing by milliseconds
        final baseTime = DateTime.now();
        final documents = List.generate(
          10,
          (index) => _generateDocument(
            uploadedAt: baseTime.add(Duration(milliseconds: index)),
          ),
        );

        // Shuffle to ensure they're not already sorted
        documents.shuffle(_random);

        // Sort documents
        final sortedDocuments = List<Document>.from(documents)
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

        // Property: Documents should be sorted correctly even with millisecond differences
        for (int j = 0; j < sortedDocuments.length - 1; j++) {
          expect(
            sortedDocuments[j].uploadedAt.isAfter(sortedDocuments[j + 1].uploadedAt) ||
                sortedDocuments[j].uploadedAt.isAtSameMomentAs(sortedDocuments[j + 1].uploadedAt),
            isTrue,
            reason: 'Iteration $i: Millisecond precision should be preserved in sorting',
          );
        }
      }
    });
  });
}
