import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/repositories/document_repository.dart';
import 'package:apartment_mgmt/repositories/data_repository.dart';
import 'package:apartment_mgmt/models/apartment.dart';
import 'package:apartment_mgmt/models/room.dart';
import 'package:apartment_mgmt/models/guest.dart';
import 'package:apartment_mgmt/supabase_config.dart';
import 'dart:math';

/// **Feature: document-manager, Property 25: Filtering returns only matching documents**
/// **Validates: Requirements 7.2**
///
/// Property: For any entity (apartment, room, or guest), filtering documents by that entity
/// should return only documents associated with that specific entity.

void main() {
  group('Document Repository Filtering Property Tests', () {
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
        'Property 25: Filtering by apartmentId returns only documents for that apartment',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        print('Skipping test: Supabase not initialized');
        return;
      }

      const iterations = 10;

      for (int i = 0; i < iterations; i++) {
        // Create test apartments
        final apartment1 = await dataRepo.createApartment(
          Apartment(
            id: '',
            name: 'Test Apartment 1 ${random.nextInt(100000)}',
            address: 'Address 1',
            bedrooms: 2,
            monthlyRent: 1000.0,
            status: ApartmentStatus.available,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

        final apartment2 = await dataRepo.createApartment(
          Apartment(
            id: '',
            name: 'Test Apartment 2 ${random.nextInt(100000)}',
            address: 'Address 2',
            bedrooms: 3,
            monthlyRent: 1500.0,
            status: ApartmentStatus.available,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

        try {
          // Upload documents for apartment1
          final doc1 = await documentRepo.uploadDocument(
            fileBytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'doc1_apt1.pdf',
            fileType: 'application/pdf',
            apartmentId: apartment1.id,
          );

          final doc2 = await documentRepo.uploadDocument(
            fileBytes: Uint8List.fromList([4, 5, 6]),
            fileName: 'doc2_apt1.pdf',
            fileType: 'application/pdf',
            apartmentId: apartment1.id,
          );

          // Upload documents for apartment2
          final doc3 = await documentRepo.uploadDocument(
            fileBytes: Uint8List.fromList([7, 8, 9]),
            fileName: 'doc1_apt2.pdf',
            fileType: 'application/pdf',
            apartmentId: apartment2.id,
          );

          // Wait for real-time updates to propagate
          await Future.delayed(const Duration(milliseconds: 500));

          // Filter documents for apartment1
          final filteredDocs = await documentRepo
              .getDocumentsForEntity(apartmentId: apartment1.id)
              .first;

          // Property: All returned documents should belong to apartment1
          expect(
            filteredDocs.every((doc) => doc.apartmentId == apartment1.id),
            isTrue,
            reason:
                'All filtered documents should have apartmentId=${apartment1.id}',
          );

          // Property: Should contain exactly the documents we uploaded for apartment1
          expect(
            filteredDocs.length,
            equals(2),
            reason: 'Should return exactly 2 documents for apartment1',
          );

          expect(
            filteredDocs.any((doc) => doc.id == doc1.id),
            isTrue,
            reason: 'Should contain doc1',
          );

          expect(
            filteredDocs.any((doc) => doc.id == doc2.id),
            isTrue,
            reason: 'Should contain doc2',
          );

          // Property: Should NOT contain documents from apartment2
          expect(
            filteredDocs.any((doc) => doc.id == doc3.id),
            isFalse,
            reason: 'Should not contain documents from apartment2',
          );

          // Cleanup
          await documentRepo.deleteDocument(doc1.id);
          await documentRepo.deleteDocument(doc2.id);
          await documentRepo.deleteDocument(doc3.id);
        } finally {
          await dataRepo.deleteApartment(apartment1.id);
          await dataRepo.deleteApartment(apartment2.id);
        }
      }
    });

    test(
        'Property 25: Filtering by roomId returns only documents for that room',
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
          // Create test rooms
          final room1 = await dataRepo.createRoom(
            Room(
              id: '',
              name: 'Room 1 ${random.nextInt(100000)}',
              apartmentId: apartment.id,
              floor: '1',
              capacity: 2,
              nightlyRate: 50.0,
              status: RoomStatus.ready,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );

          final room2 = await dataRepo.createRoom(
            Room(
              id: '',
              name: 'Room 2 ${random.nextInt(100000)}',
              apartmentId: apartment.id,
              floor: '2',
              capacity: 3,
              nightlyRate: 75.0,
              status: RoomStatus.ready,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );

          try {
            // Upload documents for room1
            final doc1 = await documentRepo.uploadDocument(
              fileBytes: Uint8List.fromList([1, 2, 3]),
              fileName: 'doc1_room1.pdf',
              fileType: 'application/pdf',
              roomId: room1.id,
            );

            // Upload documents for room2
            final doc2 = await documentRepo.uploadDocument(
              fileBytes: Uint8List.fromList([4, 5, 6]),
              fileName: 'doc1_room2.pdf',
              fileType: 'application/pdf',
              roomId: room2.id,
            );

            // Wait for real-time updates to propagate
            await Future.delayed(const Duration(milliseconds: 500));

            // Filter documents for room1
            final filteredDocs = await documentRepo
                .getDocumentsForEntity(roomId: room1.id)
                .first;

            // Property: All returned documents should belong to room1
            expect(
              filteredDocs.every((doc) => doc.roomId == room1.id),
              isTrue,
              reason: 'All filtered documents should have roomId=${room1.id}',
            );

            // Property: Should NOT contain documents from room2
            expect(
              filteredDocs.any((doc) => doc.id == doc2.id),
              isFalse,
              reason: 'Should not contain documents from room2',
            );

            // Cleanup
            await documentRepo.deleteDocument(doc1.id);
            await documentRepo.deleteDocument(doc2.id);
          } finally {
            await dataRepo.deleteRoom(room1.id);
            await dataRepo.deleteRoom(room2.id);
          }
        } finally {
          await dataRepo.deleteApartment(apartment.id);
        }
      }
    });

    test(
        'Property 25: Filtering by guestId returns only documents for that guest',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        print('Skipping test: Supabase not initialized');
        return;
      }

      const iterations = 10;

      for (int i = 0; i < iterations; i++) {
        // Create test guests
        final guest1 = await dataRepo.createGuest(
          Guest(
            id: '',
            fullName: 'Guest 1 ${random.nextInt(100000)}',
            apartment: 'Test Apartment',
            phoneNumber: '1234567890',
            email: 'guest1_${random.nextInt(100000)}@test.com',
            contractStart: DateTime.now(),
            contractEnd: DateTime.now().add(const Duration(days: 365)),
            monthlyRent: 1000.0,
            securityDeposit: 2000.0,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

        final guest2 = await dataRepo.createGuest(
          Guest(
            id: '',
            fullName: 'Guest 2 ${random.nextInt(100000)}',
            apartment: 'Test Apartment',
            phoneNumber: '0987654321',
            email: 'guest2_${random.nextInt(100000)}@test.com',
            contractStart: DateTime.now(),
            contractEnd: DateTime.now().add(const Duration(days: 365)),
            monthlyRent: 1200.0,
            securityDeposit: 2400.0,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

        try {
          // Upload documents for guest1
          final doc1 = await documentRepo.uploadDocument(
            fileBytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'doc1_guest1.pdf',
            fileType: 'application/pdf',
            guestId: guest1.id,
          );

          final doc2 = await documentRepo.uploadDocument(
            fileBytes: Uint8List.fromList([4, 5, 6]),
            fileName: 'doc2_guest1.pdf',
            fileType: 'application/pdf',
            guestId: guest1.id,
          );

          // Upload documents for guest2
          final doc3 = await documentRepo.uploadDocument(
            fileBytes: Uint8List.fromList([7, 8, 9]),
            fileName: 'doc1_guest2.pdf',
            fileType: 'application/pdf',
            guestId: guest2.id,
          );

          // Wait for real-time updates to propagate
          await Future.delayed(const Duration(milliseconds: 500));

          // Filter documents for guest1
          final filteredDocs = await documentRepo
              .getDocumentsForEntity(guestId: guest1.id)
              .first;

          // Property: All returned documents should belong to guest1
          expect(
            filteredDocs.every((doc) => doc.guestId == guest1.id),
            isTrue,
            reason: 'All filtered documents should have guestId=${guest1.id}',
          );

          // Property: Should contain exactly the documents we uploaded for guest1
          expect(
            filteredDocs.length,
            equals(2),
            reason: 'Should return exactly 2 documents for guest1',
          );

          // Property: Should NOT contain documents from guest2
          expect(
            filteredDocs.any((doc) => doc.id == doc3.id),
            isFalse,
            reason: 'Should not contain documents from guest2',
          );

          // Cleanup
          await documentRepo.deleteDocument(doc1.id);
          await documentRepo.deleteDocument(doc2.id);
          await documentRepo.deleteDocument(doc3.id);
        } finally {
          await dataRepo.deleteGuest(guest1.id);
          await dataRepo.deleteGuest(guest2.id);
        }
      }
    });
  });
}
