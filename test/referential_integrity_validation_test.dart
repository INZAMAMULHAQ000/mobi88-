import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/repositories/data_repository.dart';
import 'package:apartment_mgmt/models/apartment.dart';
import 'package:apartment_mgmt/models/room.dart';
import 'package:apartment_mgmt/models/guest.dart';

void main() {
  group('Referential Integrity Validation Tests', () {
    late DataRepository repository;

    setUp(() {
      repository = DataRepository();
    });

    tearDown(() {
      repository.dispose();
    });

    test('Room creation should fail with non-existent apartment_id', () async {
      // Create a room with a non-existent apartment_id
      final room = Room(
        id: 'test-room-1',
        name: 'Test Room',
        apartmentId: 'non-existent-apartment-id',
        floor: '1',
        capacity: 2,
        nightlyRate: 100.0,
        status: RoomStatus.ready,
      );

      // Attempt to create the room should throw an exception
      expect(
        () => repository.createRoom(room),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Apartment with ID non-existent-apartment-id does not exist'),
          ),
        ),
      );
    });

    test('Guest creation should fail with non-existent apartment_id', () async {
      // Create a guest with a non-existent apartment_id
      final guest = Guest(
        id: 'test-guest-1',
        fullName: 'Test Guest',
        apartment: 'A-1',
        apartmentId: 'non-existent-apartment-id',
        roomId: null,
        phoneNumber: '+1234567890',
        contractStart: DateTime.now(),
        contractEnd: DateTime.now().add(const Duration(days: 365)),
        monthlyRent: 1000.0,
        securityDeposit: 1000.0,
      );

      // Attempt to create the guest should throw an exception
      expect(
        () => repository.createGuest(guest),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Apartment with ID non-existent-apartment-id does not exist'),
          ),
        ),
      );
    });

    test('Guest creation should fail with non-existent room_id', () async {
      // Create a guest with a non-existent room_id
      final guest = Guest(
        id: 'test-guest-2',
        fullName: 'Test Guest 2',
        apartment: 'A-1',
        apartmentId: null,
        roomId: 'non-existent-room-id',
        phoneNumber: '+1234567890',
        contractStart: DateTime.now(),
        contractEnd: DateTime.now().add(const Duration(days: 365)),
        monthlyRent: 1000.0,
        securityDeposit: 1000.0,
      );

      // Attempt to create the guest should throw an exception
      expect(
        () => repository.createGuest(guest),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Room with ID non-existent-room-id does not exist'),
          ),
        ),
      );
    });

    test('Guest creation should succeed with null apartment_id and room_id', () async {
      // Create a guest with null apartment_id and room_id (optional fields)
      final guest = Guest(
        id: 'test-guest-3',
        fullName: 'Test Guest 3',
        apartment: 'A-1',
        apartmentId: null,
        roomId: null,
        phoneNumber: '+1234567890',
        contractStart: DateTime.now(),
        contractEnd: DateTime.now().add(const Duration(days: 365)),
        monthlyRent: 1000.0,
        securityDeposit: 1000.0,
      );

      // This should not throw an exception (but will fail due to Supabase not being initialized)
      // We're just testing that the validation passes
      expect(
        () => repository.createGuest(guest),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Supabase not initialized'),
          ),
        ),
      );
    });
  });
}
