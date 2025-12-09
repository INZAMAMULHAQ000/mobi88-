import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/supabase_config.dart';
import 'package:apartment_mgmt/models/guest.dart';
import 'package:apartment_mgmt/my_guests_screen.dart';
import 'dart:math';

/// **Feature: guest-card-crud, Property 9: Document operations update the list**
/// **Validates: Requirements 4.5**
///
/// This property test verifies that when a document is uploaded, renamed, or
/// deleted, the documents list in the detail view immediately reflects the change.
void main() {
  group('Guest Details Document Operations Property Tests', () {
    setUp(() async {
      try {
        await SupabaseConfig.initialize();
      } catch (e) {
        // Supabase not available, tests will be skipped
      }
    });

    tearDown(() async {
      await Future.delayed(const Duration(milliseconds: 100));
    });

    test(
        'Property 9: Document upload immediately updates the documents list',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        // ignore: avoid_print
        print('Skipping test: Supabase not initialized');
        return;
      }

      final repository = GuestsRepository.instance;
      final random = Random();
      final iterations = 10;

      for (var i = 0; i < iterations; i++) {
        final guestId =
            'test_guest_doc_upload_${DateTime.now().microsecondsSinceEpoch}_$i';

        // Create guest with no documents initially
        final guest = Guest(
          id: guestId,
          fullName: 'Test Guest Doc Upload $i',
          apartment: 'Test Apartment',
          apartmentId: null,
          roomId: null,
          phoneNumber: '+2348012345${i.toString().padLeft(3, '0')}',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: 10000.0,
          securityDeposit: 20000.0,
          documents: const [],
          payments: const [],
        );

        try {
          await repository.createGuest(guest);
          await Future.delayed(const Duration(milliseconds: 300));

          final controller = MyGuestsController(repository: repository);
          await Future.delayed(const Duration(milliseconds: 500));

          // Verify initial state - no documents
          var currentGuest = controller.guestById(guestId);
          expect(currentGuest, isNotNull);
          expect(currentGuest!.documents.length, equals(0),
              reason: 'Guest should have no documents initially');

          // Add a document
          final newDocument = GuestDocument(
            id: 'doc_${guestId}_new',
            guestId: guestId,
            title: 'New Document $i',
            uploadedAt: DateTime.now(),
            fileName: 'new_file_$i.pdf',
            fileExtension: 'pdf',
            fileSize: random.nextInt(10000) + 1000,
            note: 'Test note',
          );

          await controller.addDocument(guestId, newDocument);

          // Wait for real-time update
          await Future.delayed(const Duration(milliseconds: 800));

          // Property: Documents list should immediately reflect the new document
          currentGuest = controller.guestById(guestId);
          expect(currentGuest, isNotNull);
          expect(currentGuest!.documents.length, equals(1),
              reason: 'Documents list should be updated after upload');
          expect(currentGuest.documents.first.id, equals('doc_${guestId}_new'));
          expect(currentGuest.documents.first.title, equals('New Document $i'));

          controller.dispose();
        } finally {
          try {
            await repository.deleteGuest(guestId);
          } catch (e) {
            // Ignore cleanup errors
          }
        }
      }
    });

    test(
        'Property 9: Document deletion immediately updates the documents list',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        // ignore: avoid_print
        print('Skipping test: Supabase not initialized');
        return;
      }

      final repository = GuestsRepository.instance;
      final random = Random();
      final iterations = 10;

      for (var i = 0; i < iterations; i++) {
        final guestId =
            'test_guest_doc_delete_${DateTime.now().microsecondsSinceEpoch}_$i';

        // Create guest with documents
        final numDocuments = random.nextInt(3) + 2; // 2-4 documents
        final documents = List.generate(
          numDocuments,
          (index) => GuestDocument(
            id: 'doc_${guestId}_$index',
            guestId: guestId,
            title: 'Document $index',
            uploadedAt: DateTime.now(),
            fileName: 'file_$index.pdf',
            fileExtension: 'pdf',
            fileSize: random.nextInt(10000) + 1000,
          ),
        );

        final guest = Guest(
          id: guestId,
          fullName: 'Test Guest Doc Delete $i',
          apartment: 'Test Apartment',
          apartmentId: null,
          roomId: null,
          phoneNumber: '+2348012345${i.toString().padLeft(3, '0')}',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: 10000.0,
          securityDeposit: 20000.0,
          documents: documents,
          payments: const [],
        );

        try {
          await repository.createGuest(guest);
          await Future.delayed(const Duration(milliseconds: 300));

          final controller = MyGuestsController(repository: repository);
          await Future.delayed(const Duration(milliseconds: 500));

          // Verify initial state
          var currentGuest = controller.guestById(guestId);
          expect(currentGuest, isNotNull);
          expect(currentGuest!.documents.length, equals(numDocuments),
              reason: 'Guest should have all documents initially');

          // Delete the first document
          final documentToDelete = currentGuest.documents.first;
          await controller.removeDocument(guestId, documentToDelete.id);

          // Wait for real-time update
          await Future.delayed(const Duration(milliseconds: 800));

          // Property: Documents list should immediately reflect the deletion
          currentGuest = controller.guestById(guestId);
          expect(currentGuest, isNotNull);
          expect(currentGuest!.documents.length, equals(numDocuments - 1),
              reason: 'Documents list should be updated after deletion');
          expect(
            currentGuest.documents
                .any((doc) => doc.id == documentToDelete.id),
            isFalse,
            reason: 'Deleted document should not be in the list',
          );

          controller.dispose();
        } finally {
          try {
            await repository.deleteGuest(guestId);
          } catch (e) {
            // Ignore cleanup errors
          }
        }
      }
    });

    test(
        'Property 9: Document update (rename) immediately updates the documents list',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        // ignore: avoid_print
        print('Skipping test: Supabase not initialized');
        return;
      }

      final repository = GuestsRepository.instance;
      final random = Random();
      final iterations = 10;

      for (var i = 0; i < iterations; i++) {
        final guestId =
            'test_guest_doc_update_${DateTime.now().microsecondsSinceEpoch}_$i';

        // Create guest with a document
        final document = GuestDocument(
          id: 'doc_${guestId}_original',
          guestId: guestId,
          title: 'Original Title $i',
          uploadedAt: DateTime.now(),
          fileName: 'original_file_$i.pdf',
          fileExtension: 'pdf',
          fileSize: random.nextInt(10000) + 1000,
          note: 'Original note',
        );

        final guest = Guest(
          id: guestId,
          fullName: 'Test Guest Doc Update $i',
          apartment: 'Test Apartment',
          apartmentId: null,
          roomId: null,
          phoneNumber: '+2348012345${i.toString().padLeft(3, '0')}',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: 10000.0,
          securityDeposit: 20000.0,
          documents: [document],
          payments: const [],
        );

        try {
          await repository.createGuest(guest);
          await Future.delayed(const Duration(milliseconds: 300));

          final controller = MyGuestsController(repository: repository);
          await Future.delayed(const Duration(milliseconds: 500));

          // Verify initial state
          var currentGuest = controller.guestById(guestId);
          expect(currentGuest, isNotNull);
          expect(currentGuest!.documents.length, equals(1));
          expect(currentGuest.documents.first.title, equals('Original Title $i'));

          // Update the document (rename)
          final updatedDocument = document.copyWith(
            title: 'Updated Title $i',
            note: 'Updated note',
          );

          await controller.updateDocument(
              guestId, document.id, updatedDocument);

          // Wait for real-time update
          await Future.delayed(const Duration(milliseconds: 800));

          // Property: Documents list should immediately reflect the update
          currentGuest = controller.guestById(guestId);
          expect(currentGuest, isNotNull);
          expect(currentGuest!.documents.length, equals(1),
              reason: 'Should still have one document');
          expect(currentGuest.documents.first.title, equals('Updated Title $i'),
              reason: 'Document title should be updated');
          expect(currentGuest.documents.first.note, equals('Updated note'),
              reason: 'Document note should be updated');

          controller.dispose();
        } finally {
          try {
            await repository.deleteGuest(guestId);
          } catch (e) {
            // Ignore cleanup errors
          }
        }
      }
    });

    test(
        'Property 9: Multiple document operations update the list correctly',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        // ignore: avoid_print
        print('Skipping test: Supabase not initialized');
        return;
      }

      final repository = GuestsRepository.instance;
      final random = Random();
      final iterations = 5;

      for (var i = 0; i < iterations; i++) {
        final guestId =
            'test_guest_doc_multi_${DateTime.now().microsecondsSinceEpoch}_$i';

        // Create guest with initial documents
        final initialDocuments = List.generate(
          2,
          (index) => GuestDocument(
            id: 'doc_${guestId}_initial_$index',
            guestId: guestId,
            title: 'Initial Document $index',
            uploadedAt: DateTime.now(),
            fileName: 'initial_$index.pdf',
            fileExtension: 'pdf',
            fileSize: random.nextInt(10000) + 1000,
          ),
        );

        final guest = Guest(
          id: guestId,
          fullName: 'Test Guest Doc Multi $i',
          apartment: 'Test Apartment',
          apartmentId: null,
          roomId: null,
          phoneNumber: '+2348012345${i.toString().padLeft(3, '0')}',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: 10000.0,
          securityDeposit: 20000.0,
          documents: initialDocuments,
          payments: const [],
        );

        try {
          await repository.createGuest(guest);
          await Future.delayed(const Duration(milliseconds: 300));

          final controller = MyGuestsController(repository: repository);
          await Future.delayed(const Duration(milliseconds: 500));

          // Verify initial state - 2 documents
          var currentGuest = controller.guestById(guestId);
          expect(currentGuest!.documents.length, equals(2));

          // Add a new document
          final newDoc = GuestDocument(
            id: 'doc_${guestId}_new',
            guestId: guestId,
            title: 'New Document',
            uploadedAt: DateTime.now(),
            fileName: 'new.pdf',
            fileExtension: 'pdf',
            fileSize: 5000,
          );

          await controller.addDocument(guestId, newDoc);
          await Future.delayed(const Duration(milliseconds: 800));

          // Should have 3 documents now
          currentGuest = controller.guestById(guestId);
          expect(currentGuest!.documents.length, equals(3),
              reason: 'Should have 3 documents after adding one');

          // Delete one document
          await controller.removeDocument(
              guestId, initialDocuments.first.id);
          await Future.delayed(const Duration(milliseconds: 800));

          // Should have 2 documents now
          currentGuest = controller.guestById(guestId);
          expect(currentGuest!.documents.length, equals(2),
              reason: 'Should have 2 documents after deleting one');

          controller.dispose();
        } finally {
          try {
            await repository.deleteGuest(guestId);
          } catch (e) {
            // Ignore cleanup errors
          }
        }
      }
    });
  });
}
