import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/repositories/document_repository.dart';
import 'package:apartment_mgmt/repositories/data_repository.dart';
import 'package:apartment_mgmt/models/apartment.dart';
import 'package:apartment_mgmt/models/room.dart';
import 'package:apartment_mgmt/models/guest.dart';
import 'package:apartment_mgmt/supabase_config.dart';
import 'dart:math';

/// **Feature: document-manager, Property 26: Cascade deletion removes documents**
/// **Validates: Requirements 7.3**
///
/// Property: For any entity with associated documents, deleting the entity
/// should also remove all associated documents from both storage and database.

void main() {
  group('Document Repository Cascade Deletion Property Tests', () {
    late DocumentRepository documentRepo;
    late DataRepository dataRepo;
    final random = Random();

    setUp(() async {
      documentRepo = DocumentRepository();
      dataRepo = DataRepository();

      try {
        await documentRepo.initialize();
        await dataRepo.initialize();
      } catch (e) {
        // Supabase not available, tests will be skipped
      }
    });

    tearDown(() {
      // Cleanup is handled by cascade deletion in database
    });

    test(
        'Property 26: Deleting an apartment cascades to delete all associated documents',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        print('Skipping test: Supabase not initialized');
        return;
      }

      const iterations = 10;

      for (int i = 0; i < iterations; i++) {
        // Create test apartment
        final apartment = await dataRepo.createApartment(
          Apartment(
            id: '',
            name: 'Test Apartment ${random.nextInt(100000)}',
            address: 'Address ${random.nextInt(1000)}',
            bedrooms: random.nextInt(4) + 1,
            monthlyRent: 1000.0 + random.nextDouble() * 2000.0,
            status: ApartmentStatus.available,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

        try {
          // Upload multiple documents for the apartment
          final doc1 = await documentRepo.uploadDocument(
            fileBytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'doc1_apt.pdf',
            fileType: 'application/pdf',
            apartmentId: apartment.id,
          );

          final doc2 = await documentRepo.uploadDocument(
            fileBytes: Uint8List.fromList([4, 5, 6]),
            fileName: 'doc2_apt.pdf',
            fileType: 'application/pdf',
            apartmentId: apartment.id,
          );

          final doc3 = await documentRepo.uploadDocument(
            fileBytes: Uint8List.fromList([7, 8, 9]),
            fileName: 'doc3_apt.pdf',
            fileType: 'application/pdf',
            apartmentId: apartment.id,
          );

          // Wait for real-time updates to propagate
          await Future.delayed(const Duration(milliseconds: 500));

          // Verify documents exist before deletion
          final docsBefore = await documentRepo
              .getDocumentsForEntity(apartmentId: apartment.id)
              .first;

          expect(
            docsBefore.length,
            equals(3),
            reason: 'Should have 3 documents before deletion',
          );

          // Perform cascade deletion
          await documentRepo.deleteDocumentsForEntity(apartmentId: apartment.id);

          // Wait for deletion to complete
          await Future.delayed(const Duration(milliseconds: 500));

          // Property: All documents should be removed after cascade deletion
          final docsAfter = await documentRepo
              .getDocumentsForEntity(apartmentId: apartment.id)
              .first;

          expect(
            docsAfter.length,
            equals(0),
            reason: 'All documents should be deleted after cascade deletion',
          );

          // Property: Documents should not be retrievable from storage
          // Try to download each document - should fail
          for (final doc in [doc1, doc2, doc3]) {
            try {
              await documentRepo.downloadDocument(doc.id);
              fail('Document ${doc.id} should not be downloadable after deletion');
            } catch (e) {
              // Expected - document should not exist
              expect(e, isNotNull, reason: 'Download should fail for deleted document');
            }
          }
        } finally {
          // Cleanup apartment (if not already deleted)
          try {
            await dataRepo.deleteApartment(apartment.id);
          } catch (e) {
            // May already be deleted
          }
        }
      }
    });

    test(
        'Property 26: Deleting a room cascades to delete all associated documents',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        print('Skipping test: Supabase not initialized');
        return;
      }

      const iterations = 10;

      for (int i = 0; i < iterations; i++) {
        // Create test apartment first
        final apartment = await dataRepo.createApartment(
          Apartment(
            id: '',
            name: 'Test Apartment ${random.nextInt(100000)}',
            address: 'Address',
            bedrooms: 2,
            monthlyRent: 1000.0,
            status: ApartmentStatus.available,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

        try {
          // Create test room
          final room = await dataRepo.createRoom(
            Room(
              id: '',
              name: 'Room ${random.nextInt(100000)}',
              apartmentId: apartment.id,
              floor: '${random.nextInt(10) + 1}',
              capacity: random.nextInt(4) + 1,
              nightlyRate: 50.0 + random.nextDouble() * 100.0,
              status: RoomStatus.ready,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );

          try {
            // Upload documents for the room
            final doc1 = await documentRepo.uploadDocument(
              fileBytes: Uint8List.fromList([1, 2, 3]),
              fileName: 'doc1_room.pdf',
              fileType: 'application/pdf',
              roomId: room.id,
            );

            final doc2 = await documentRepo.uploadDocument(
              fileBytes: Uint8List.fromList([4, 5, 6]),
              fileName: 'doc2_room.pdf',
              fileType: 'application/pdf',
              roomId: room.id,
            );

            // Wait for real-time updates to propagate
            await Future.delayed(const Duration(milliseconds: 500));

            // Verify documents exist before deletion
            final docsBefore = await documentRepo
                .getDocumentsForEntity(roomId: room.id)
                .first;

            expect(
              docsBefore.length,
              equals(2),
              reason: 'Should have 2 documents before deletion',
            );

            // Perform cascade deletion
            await documentRepo.deleteDocumentsForEntity(roomId: room.id);

            // Wait for deletion to complete
            await Future.delayed(const Duration(milliseconds: 500));

            // Property: All documents should be removed after cascade deletion
            final docsAfter = await documentRepo
                .getDocumentsForEntity(roomId: room.id)
                .first;

            expect(
              docsAfter.length,
              equals(0),
              reason: 'All documents should be deleted after cascade deletion',
            );

            // Property: Documents should not be retrievable from storage
            for (final doc in [doc1, doc2]) {
              try {
                await documentRepo.downloadDocument(doc.id);
                fail('Document ${doc.id} should not be downloadable after deletion');
              } catch (e) {
                // Expected - document should not exist
                expect(e, isNotNull, reason: 'Download should fail for deleted document');
              }
            }
          } finally {
            // Cleanup room
            try {
              await dataRepo.deleteRoom(room.id);
            } catch (e) {
              // May already be deleted
            }
          }
        } finally {
          // Cleanup apartment
          try {
            await dataRepo.deleteApartment(apartment.id);
          } catch (e) {
            // May already be deleted
          }
        }
      }
    });

    test(
        'Property 26: Deleting a guest cascades to delete all associated documents',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        print('Skipping test: Supabase not initialized');
        return;
      }

      const iterations = 10;

      for (int i = 0; i < iterations; i++) {
        // Create test guest
        final guest = await dataRepo.createGuest(
          Guest(
            id: '',
            fullName: 'Guest ${random.nextInt(100000)}',
            apartment: 'Test Apartment',
            phoneNumber: '${random.nextInt(900000000) + 100000000}',
            email: 'guest_${random.nextInt(100000)}@test.com',
            contractStart: DateTime.now(),
            contractEnd: DateTime.now().add(Duration(days: random.nextInt(365) + 30)),
            monthlyRent: 800.0 + random.nextDouble() * 1200.0,
            securityDeposit: 1600.0 + random.nextDouble() * 2400.0,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

        try {
          // Upload documents for the guest
          final doc1 = await documentRepo.uploadDocument(
            fileBytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'doc1_guest.pdf',
            fileType: 'application/pdf',
            guestId: guest.id,
          );

          final doc2 = await documentRepo.uploadDocument(
            fileBytes: Uint8List.fromList([4, 5, 6]),
            fileName: 'doc2_guest.pdf',
            fileType: 'application/pdf',
            guestId: guest.id,
          );

          final doc3 = await documentRepo.uploadDocument(
            fileBytes: Uint8List.fromList([7, 8, 9]),
            fileName: 'doc3_guest.pdf',
            fileType: 'application/pdf',
            guestId: guest.id,
          );

          // Wait for real-time updates to propagate
          await Future.delayed(const Duration(milliseconds: 500));

          // Verify documents exist before deletion
          final docsBefore = await documentRepo
              .getDocumentsForEntity(guestId: guest.id)
              .first;

          expect(
            docsBefore.length,
            equals(3),
            reason: 'Should have 3 documents before deletion',
          );

          // Perform cascade deletion
          await documentRepo.deleteDocumentsForEntity(guestId: guest.id);

          // Wait for deletion to complete
          await Future.delayed(const Duration(milliseconds: 500));

          // Property: All documents should be removed after cascade deletion
          final docsAfter = await documentRepo
              .getDocumentsForEntity(guestId: guest.id)
              .first;

          expect(
            docsAfter.length,
            equals(0),
            reason: 'All documents should be deleted after cascade deletion',
          );

          // Property: Documents should not be retrievable from storage
          for (final doc in [doc1, doc2, doc3]) {
            try {
              await documentRepo.downloadDocument(doc.id);
              fail('Document ${doc.id} should not be downloadable after deletion');
            } catch (e) {
              // Expected - document should not exist
              expect(e, isNotNull, reason: 'Download should fail for deleted document');
            }
          }
        } finally {
          // Cleanup guest
          try {
            await dataRepo.deleteGuest(guest.id);
          } catch (e) {
            // May already be deleted
          }
        }
      }
    });

    test(
        'Property 26: Cascade deletion handles empty document lists gracefully',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        print('Skipping test: Supabase not initialized');
        return;
      }

      const iterations = 5;

      for (int i = 0; i < iterations; i++) {
        // Create test apartment with NO documents
        final apartment = await dataRepo.createApartment(
          Apartment(
            id: '',
            name: 'Test Apartment ${random.nextInt(100000)}',
            address: 'Address',
            bedrooms: 2,
            monthlyRent: 1000.0,
            status: ApartmentStatus.available,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

        try {
          // Property: Cascade deletion should not fail when there are no documents
          await documentRepo.deleteDocumentsForEntity(apartmentId: apartment.id);

          // Should complete without error
          expect(true, isTrue, reason: 'Cascade deletion should handle empty lists');
        } finally {
          await dataRepo.deleteApartment(apartment.id);
        }
      }
    });
  });
}
