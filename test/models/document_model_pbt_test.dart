import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/document.dart';

/// Helper function to generate random test data
final _random = Random();

String _generateId() => 'test-${_random.nextInt(1000000)}';

String _generateFileName() {
  final names = ['contract', 'invoice', 'receipt', 'report', 'photo', 'document'];
  final name = names[_random.nextInt(names.length)];
  return '$name-${_random.nextInt(1000)}';
}

DocumentFileType _generateFileType() {
  return DocumentFileType.values[_random.nextInt(DocumentFileType.values.length)];
}

int _generateFileSize() {
  // Generate file sizes between 1 byte and 10MB
  return _random.nextInt(10 * 1024 * 1024) + 1;
}

String _generateStoragePath(String? entityType, String? entityId, String documentId, String fileName) {
  if (entityType == null || entityId == null) {
    return 'documents/unassociated/$documentId\_$fileName';
  }
  return 'documents/$entityType/$entityId/$documentId\_$fileName';
}

Document _generateDocument({
  String? apartmentId,
  String? roomId,
  String? guestId,
}) {
  final id = _generateId();
  final fileName = _generateFileName();
  final fileType = _generateFileType();
  final fileSize = _generateFileSize();
  final uploadedAt = DateTime.now().subtract(Duration(days: _random.nextInt(365)));
  final uploadedBy = _generateId();
  
  String? entityType;
  String? entityId;
  
  if (apartmentId != null) {
    entityType = 'apartments';
    entityId = apartmentId;
  } else if (roomId != null) {
    entityType = 'rooms';
    entityId = roomId;
  } else if (guestId != null) {
    entityType = 'guests';
    entityId = guestId;
  }
  
  final storagePath = _generateStoragePath(entityType, entityId, id, fileName);
  
  return Document(
    id: id,
    fileName: fileName,
    fileType: fileType,
    fileSize: fileSize,
    uploadedAt: uploadedAt,
    uploadedBy: uploadedBy,
    apartmentId: apartmentId,
    roomId: roomId,
    guestId: guestId,
    storagePath: storagePath,
    createdAt: _random.nextBool() ? uploadedAt : null,
    updatedAt: _random.nextBool() ? uploadedAt.add(Duration(hours: _random.nextInt(24))) : null,
  );
}

/// Property-Based Testing for Document Model
/// 
/// These tests verify universal properties that should hold across all valid
/// executions of the system, running each property test with 100+ iterations
/// to ensure correctness across a wide range of inputs.

void main() {
  group('Document Model Property-Based Tests', () {
    /// **Feature: document-manager, Property 2: Upload stores complete metadata**
    /// 
    /// For any uploaded document, the database record should contain all required
    /// metadata fields: filename, file type, file size, upload timestamp, and
    /// uploader user ID.
    /// 
    /// **Validates: Requirements 1.2**
    test('Property 2: Upload stores complete metadata', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a random document with all metadata
        final document = _generateDocument(
          apartmentId: _random.nextBool() ? _generateId() : null,
          roomId: _random.nextBool() ? _generateId() : null,
          guestId: _random.nextBool() ? _generateId() : null,
        );

        // Property: All required metadata fields must be present and non-empty
        expect(document.id, isNotEmpty,
            reason: 'Iteration $i: Document id should not be empty');
        
        expect(document.fileName, isNotEmpty,
            reason: 'Iteration $i: Document fileName should not be empty');
        
        expect(document.fileType, isNotNull,
            reason: 'Iteration $i: Document fileType should not be null');
        
        expect(document.fileSize, greaterThan(0),
            reason: 'Iteration $i: Document fileSize should be greater than 0');
        
        expect(document.uploadedAt, isNotNull,
            reason: 'Iteration $i: Document uploadedAt should not be null');
        
        expect(document.uploadedBy, isNotEmpty,
            reason: 'Iteration $i: Document uploadedBy should not be empty');
        
        expect(document.storagePath, isNotEmpty,
            reason: 'Iteration $i: Document storagePath should not be empty');

        // Test serialization round-trip to ensure metadata is preserved
        final json = document.toJson();
        
        // Verify all required fields are in JSON
        expect(json['id'], equals(document.id),
            reason: 'Iteration $i: JSON should contain correct id');
        
        expect(json['file_name'], equals(document.fileName),
            reason: 'Iteration $i: JSON should contain correct file_name');
        
        expect(json['file_type'], equals(document.fileType.dbValue),
            reason: 'Iteration $i: JSON should contain correct file_type');
        
        expect(json['file_size'], equals(document.fileSize),
            reason: 'Iteration $i: JSON should contain correct file_size');
        
        expect(json['uploaded_at'], isNotNull,
            reason: 'Iteration $i: JSON should contain uploaded_at');
        
        expect(json['uploaded_by'], equals(document.uploadedBy),
            reason: 'Iteration $i: JSON should contain correct uploaded_by');
        
        expect(json['storage_path'], equals(document.storagePath),
            reason: 'Iteration $i: JSON should contain correct storage_path');

        // Test deserialization to ensure metadata is correctly parsed
        final deserializedDocument = Document.fromJson(json);
        
        expect(deserializedDocument.id, equals(document.id),
            reason: 'Iteration $i: Deserialized id should match original');
        
        expect(deserializedDocument.fileName, equals(document.fileName),
            reason: 'Iteration $i: Deserialized fileName should match original');
        
        expect(deserializedDocument.fileType, equals(document.fileType),
            reason: 'Iteration $i: Deserialized fileType should match original');
        
        expect(deserializedDocument.fileSize, equals(document.fileSize),
            reason: 'Iteration $i: Deserialized fileSize should match original');
        
        expect(deserializedDocument.uploadedAt.toIso8601String(), 
            equals(document.uploadedAt.toIso8601String()),
            reason: 'Iteration $i: Deserialized uploadedAt should match original');
        
        expect(deserializedDocument.uploadedBy, equals(document.uploadedBy),
            reason: 'Iteration $i: Deserialized uploadedBy should match original');
        
        expect(deserializedDocument.storagePath, equals(document.storagePath),
            reason: 'Iteration $i: Deserialized storagePath should match original');
      }
    });

    test('Property 2: Upload stores complete metadata - with entity associations', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Test with different entity associations
        final entityType = _random.nextInt(4); // 0: none, 1: apartment, 2: room, 3: guest
        
        Document document;
        switch (entityType) {
          case 1:
            document = _generateDocument(apartmentId: _generateId());
            expect(document.apartmentId, isNotNull,
                reason: 'Iteration $i: Document with apartment should have apartmentId');
            expect(document.roomId, isNull,
                reason: 'Iteration $i: Document with apartment should not have roomId');
            expect(document.guestId, isNull,
                reason: 'Iteration $i: Document with apartment should not have guestId');
            break;
          case 2:
            document = _generateDocument(roomId: _generateId());
            expect(document.roomId, isNotNull,
                reason: 'Iteration $i: Document with room should have roomId');
            expect(document.apartmentId, isNull,
                reason: 'Iteration $i: Document with room should not have apartmentId');
            expect(document.guestId, isNull,
                reason: 'Iteration $i: Document with room should not have guestId');
            break;
          case 3:
            document = _generateDocument(guestId: _generateId());
            expect(document.guestId, isNotNull,
                reason: 'Iteration $i: Document with guest should have guestId');
            expect(document.apartmentId, isNull,
                reason: 'Iteration $i: Document with guest should not have apartmentId');
            expect(document.roomId, isNull,
                reason: 'Iteration $i: Document with guest should not have roomId');
            break;
          default:
            document = _generateDocument();
            expect(document.apartmentId, isNull,
                reason: 'Iteration $i: Document without entity should not have apartmentId');
            expect(document.roomId, isNull,
                reason: 'Iteration $i: Document without entity should not have roomId');
            expect(document.guestId, isNull,
                reason: 'Iteration $i: Document without entity should not have guestId');
        }

        // Verify metadata completeness through serialization
        final json = document.toJson();
        final deserializedDocument = Document.fromJson(json);

        // Verify entity associations are preserved
        expect(deserializedDocument.apartmentId, equals(document.apartmentId),
            reason: 'Iteration $i: Deserialized apartmentId should match original');
        
        expect(deserializedDocument.roomId, equals(document.roomId),
            reason: 'Iteration $i: Deserialized roomId should match original');
        
        expect(deserializedDocument.guestId, equals(document.guestId),
            reason: 'Iteration $i: Deserialized guestId should match original');
      }
    });

    test('Property 2: Upload stores complete metadata - all file types', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Test each file type to ensure metadata is complete for all types
        for (final fileType in DocumentFileType.values) {
          final document = Document(
            id: _generateId(),
            fileName: _generateFileName() + fileType.extension,
            fileType: fileType,
            fileSize: _generateFileSize(),
            uploadedAt: DateTime.now(),
            uploadedBy: _generateId(),
            storagePath: 'documents/test/${_generateId()}',
          );

          // Verify all metadata is present
          expect(document.id, isNotEmpty,
              reason: 'Iteration $i, FileType ${fileType.label}: id should not be empty');
          
          expect(document.fileName, isNotEmpty,
              reason: 'Iteration $i, FileType ${fileType.label}: fileName should not be empty');
          
          expect(document.fileType, equals(fileType),
              reason: 'Iteration $i, FileType ${fileType.label}: fileType should match');
          
          expect(document.fileSize, greaterThan(0),
              reason: 'Iteration $i, FileType ${fileType.label}: fileSize should be positive');

          // Test serialization preserves file type
          final json = document.toJson();
          final deserialized = Document.fromJson(json);
          
          expect(deserialized.fileType, equals(fileType),
              reason: 'Iteration $i, FileType ${fileType.label}: Deserialized fileType should match');
        }
      }
    });

    test('Property 2: Upload stores complete metadata - copyWith preserves metadata', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final originalDocument = _generateDocument(
          apartmentId: _random.nextBool() ? _generateId() : null,
        );

        // Update document using copyWith (simulating rename operation)
        final updatedDocument = originalDocument.copyWith(
          fileName: 'updated-${_generateFileName()}',
        );

        // Property: All original metadata except fileName should be preserved
        expect(updatedDocument.id, equals(originalDocument.id),
            reason: 'Iteration $i: copyWith should preserve id');
        
        expect(updatedDocument.fileType, equals(originalDocument.fileType),
            reason: 'Iteration $i: copyWith should preserve fileType');
        
        expect(updatedDocument.fileSize, equals(originalDocument.fileSize),
            reason: 'Iteration $i: copyWith should preserve fileSize');
        
        expect(updatedDocument.uploadedAt, equals(originalDocument.uploadedAt),
            reason: 'Iteration $i: copyWith should preserve uploadedAt');
        
        expect(updatedDocument.uploadedBy, equals(originalDocument.uploadedBy),
            reason: 'Iteration $i: copyWith should preserve uploadedBy');
        
        expect(updatedDocument.storagePath, equals(originalDocument.storagePath),
            reason: 'Iteration $i: copyWith should preserve storagePath');
        
        expect(updatedDocument.apartmentId, equals(originalDocument.apartmentId),
            reason: 'Iteration $i: copyWith should preserve apartmentId');
        
        expect(updatedDocument.roomId, equals(originalDocument.roomId),
            reason: 'Iteration $i: copyWith should preserve roomId');
        
        expect(updatedDocument.guestId, equals(originalDocument.guestId),
            reason: 'Iteration $i: copyWith should preserve guestId');

        // Verify the fileName was actually updated
        expect(updatedDocument.fileName, isNot(equals(originalDocument.fileName)),
            reason: 'Iteration $i: copyWith should update fileName');
      }
    });
  });
}
