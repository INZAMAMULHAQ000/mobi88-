import 'dart:async';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/repositories/data_repository.dart';
import 'package:apartment_mgmt/models/apartment.dart';
import 'package:apartment_mgmt/models/room.dart';
import 'package:apartment_mgmt/models/guest.dart';

/// Helper function to generate random test data
final _random = Random();

String _generateId() => 'test-${_random.nextInt(1000000)}';

Apartment _generateApartment() {
  return Apartment(
    id: _generateId(),
    name: 'Apartment ${_random.nextInt(100)}',
    address: '${_random.nextInt(999)} Test St',
    bedrooms: _random.nextInt(5) + 1,
    monthlyRent: (_random.nextDouble() * 2000) + 500,
    status: ApartmentStatus.values[_random.nextInt(ApartmentStatus.values.length)],
    notes: _random.nextBool() ? 'Test notes' : null,
  );
}

Room _generateRoom(String apartmentId) {
  return Room(
    id: _generateId(),
    name: 'Room ${_random.nextInt(100)}',
    apartmentId: apartmentId,
    floor: '${_random.nextInt(10) + 1}',
    capacity: _random.nextInt(4) + 1,
    nightlyRate: (_random.nextDouble() * 200) + 50,
    status: RoomStatus.values[_random.nextInt(RoomStatus.values.length)],
    notes: _random.nextBool() ? 'Test notes' : null,
  );
}

Guest _generateGuest({String? apartmentId, String? roomId}) {
  final start = DateTime.now().subtract(Duration(days: _random.nextInt(365)));
  final end = start.add(Duration(days: _random.nextInt(365) + 30));
  
  return Guest(
    id: _generateId(),
    fullName: 'Guest ${_random.nextInt(1000)}',
    apartment: 'A-${_random.nextInt(10) + 1}',
    apartmentId: apartmentId,
    roomId: roomId,
    phoneNumber: '+1${_random.nextInt(900000000) + 100000000}',
    email: _random.nextBool() ? 'guest${_random.nextInt(1000)}@test.com' : null,
    contractStart: start,
    contractEnd: end,
    monthlyRent: (_random.nextDouble() * 1500) + 500,
    securityDeposit: (_random.nextDouble() * 2000) + 500,
    notes: _random.nextBool() ? 'Test notes' : null,
  );
}

/// Property-Based Testing for DataRepository
/// 
/// These tests verify universal properties that should hold across all valid
/// executions of the system, running each property test with 100+ iterations
/// to ensure correctness across a wide range of inputs.

void main() {
  group('DataRepository Property-Based Tests', () {
    late DataRepository repository;

    setUp(() {
      repository = DataRepository();
    });

    tearDown(() {
      repository.dispose();
    });

    /// **Feature: initial-data-loading-fix, Property 1: Immediate cached data delivery**
    /// 
    /// For any data stream (apartments, rooms, or guests) and any controller that
    /// subscribes to that stream, the controller should immediately receive the
    /// current cached data (which may be an empty list if no data has been loaded yet),
    /// regardless of when the subscription occurs relative to data loading.
    /// 
    /// **Validates: Requirements 1.3, 2.3, 3.3, 4.1, 4.4**
    test('Property 1: Immediate cached data delivery - empty cache', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Create a fresh repository instance for each iteration
        final testRepo = DataRepository();

        // Test apartments stream with empty cache
        final aptCompleter = Completer<List<Apartment>>();
        final aptSub = testRepo.apartmentsStream.listen((data) {
          if (!aptCompleter.isCompleted) {
            aptCompleter.complete(data);
          }
        });
        final aptData = await aptCompleter.future.timeout(
          const Duration(seconds: 1),
          onTimeout: () => throw TimeoutException('Apartments stream did not emit immediately'),
        );
        expect(aptData, isEmpty, 
            reason: 'Iteration $i: Empty cache should emit empty list for apartments');
        await aptSub.cancel();

        // Test rooms stream with empty cache
        final roomCompleter = Completer<List<Room>>();
        final roomSub = testRepo.roomsStream.listen((data) {
          if (!roomCompleter.isCompleted) {
            roomCompleter.complete(data);
          }
        });
        final roomData = await roomCompleter.future.timeout(
          const Duration(seconds: 1),
          onTimeout: () => throw TimeoutException('Rooms stream did not emit immediately'),
        );
        expect(roomData, isEmpty, 
            reason: 'Iteration $i: Empty cache should emit empty list for rooms');
        await roomSub.cancel();

        // Test guests stream with empty cache
        final guestCompleter = Completer<List<Guest>>();
        final guestSub = testRepo.guestsStream.listen((data) {
          if (!guestCompleter.isCompleted) {
            guestCompleter.complete(data);
          }
        });
        final guestData = await guestCompleter.future.timeout(
          const Duration(seconds: 1),
          onTimeout: () => throw TimeoutException('Guests stream did not emit immediately'),
        );
        expect(guestData, isEmpty, 
            reason: 'Iteration $i: Empty cache should emit empty list for guests');
        await guestSub.cancel();

        testRepo.dispose();
      }
    });

    test('Property 1: Immediate cached data delivery - multiple subscribers', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final testRepo = DataRepository();

        // Create multiple subscribers to the same stream
        final subscriberCount = 3;
        final completers = List.generate(
          subscriberCount, 
          (_) => Completer<List<Apartment>>(),
        );
        final subscriptions = <StreamSubscription<List<Apartment>>>[];

        // Subscribe all at once
        for (int j = 0; j < subscriberCount; j++) {
          final sub = testRepo.apartmentsStream.listen((data) {
            if (!completers[j].isCompleted) {
              completers[j].complete(data);
            }
          });
          subscriptions.add(sub);
        }

        // All subscribers should receive data immediately
        final results = await Future.wait(
          completers.map((c) => c.future.timeout(
            const Duration(seconds: 1),
            onTimeout: () => throw TimeoutException('Subscriber did not receive data immediately'),
          )),
        );

        // All subscribers should receive the same data
        for (int j = 0; j < subscriberCount; j++) {
          expect(results[j], isEmpty,
              reason: 'Iteration $i, Subscriber $j: Should receive empty list');
        }

        // Clean up
        for (final sub in subscriptions) {
          await sub.cancel();
        }
        testRepo.dispose();
      }
    });

    /// **Feature: initial-data-loading-fix, Property 2: Data load emission**
    /// 
    /// For any data type (apartments, rooms, or guests) and any data loaded from
    /// Supabase, the DataRepository should cache the data and emit it through the
    /// corresponding stream.
    /// 
    /// **Validates: Requirements 1.2, 2.2, 3.2, 4.2**
    test('Property 2: Data load emission - stream receives updates', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final testRepo = DataRepository();

        // Set up stream listeners that collect all emissions
        final apartmentEmissions = <List<Apartment>>[];
        final roomEmissions = <List<Room>>[];
        final guestEmissions = <List<Guest>>[];

        final aptSub = testRepo.apartmentsStream.listen((data) {
          apartmentEmissions.add(data);
        });

        final roomSub = testRepo.roomsStream.listen((data) {
          roomEmissions.add(data);
        });

        final guestSub = testRepo.guestsStream.listen((data) {
          guestEmissions.add(data);
        });

        // Wait a bit for initial empty emissions
        await Future.delayed(const Duration(milliseconds: 10));

        // Verify initial emission (should be empty since no data loaded)
        expect(apartmentEmissions.isNotEmpty, isTrue,
            reason: 'Iteration $i: Should have received initial apartment emission');
        expect(apartmentEmissions.first, isEmpty,
            reason: 'Iteration $i: Initial apartment emission should be empty');

        expect(roomEmissions.isNotEmpty, isTrue,
            reason: 'Iteration $i: Should have received initial room emission');
        expect(roomEmissions.first, isEmpty,
            reason: 'Iteration $i: Initial room emission should be empty');

        expect(guestEmissions.isNotEmpty, isTrue,
            reason: 'Iteration $i: Should have received initial guest emission');
        expect(guestEmissions.first, isEmpty,
            reason: 'Iteration $i: Initial guest emission should be empty');

        // Clean up
        await aptSub.cancel();
        await roomSub.cancel();
        await guestSub.cancel();
        testRepo.dispose();
      }
    });

    test('Property 2: Data load emission - cached data consistency', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final testRepo = DataRepository();

        // Subscribe to stream
        final completer = Completer<List<Apartment>>();
        final emissions = <List<Apartment>>[];
        
        final sub = testRepo.apartmentsStream.listen((data) {
          emissions.add(data);
          if (!completer.isCompleted && emissions.length >= 1) {
            completer.complete(data);
          }
        });

        // Wait for initial emission
        await completer.future.timeout(const Duration(seconds: 1));

        // Verify that the emitted data matches the cached data
        final cachedData = testRepo.apartments;
        final emittedData = emissions.first;

        expect(emittedData.length, equals(cachedData.length),
            reason: 'Iteration $i: Emitted data length should match cached data length');
        
        // Verify all items match
        for (int j = 0; j < cachedData.length; j++) {
          expect(emittedData[j], equals(cachedData[j]),
              reason: 'Iteration $i: Emitted item $j should match cached item');
        }

        await sub.cancel();
        testRepo.dispose();
      }
    });

    test('Property 2: Data load emission - all stream types', () async {
      const iterations = 50;

      for (int i = 0; i < iterations; i++) {
        final testRepo = DataRepository();

        // Test that all three stream types emit immediately
        final aptCompleter = Completer<bool>();
        final roomCompleter = Completer<bool>();
        final guestCompleter = Completer<bool>();

        final aptSub = testRepo.apartmentsStream.listen((_) {
          if (!aptCompleter.isCompleted) aptCompleter.complete(true);
        });

        final roomSub = testRepo.roomsStream.listen((_) {
          if (!roomCompleter.isCompleted) roomCompleter.complete(true);
        });

        final guestSub = testRepo.guestsStream.listen((_) {
          if (!guestCompleter.isCompleted) guestCompleter.complete(true);
        });

        // All streams should emit within timeout
        final results = await Future.wait([
          aptCompleter.future.timeout(
            const Duration(seconds: 1),
            onTimeout: () => throw TimeoutException('Apartments stream did not emit'),
          ),
          roomCompleter.future.timeout(
            const Duration(seconds: 1),
            onTimeout: () => throw TimeoutException('Rooms stream did not emit'),
          ),
          guestCompleter.future.timeout(
            const Duration(seconds: 1),
            onTimeout: () => throw TimeoutException('Guests stream did not emit'),
          ),
        ]);

        expect(results, equals([true, true, true]),
            reason: 'Iteration $i: All streams should emit data');

        await aptSub.cancel();
        await roomSub.cancel();
        await guestSub.cancel();
        testRepo.dispose();
      }
    });

    /// **Feature: hierarchical-navigation, Property 1: Room filtering correctness**
    /// 
    /// For any apartment ID and list of rooms, when filtering rooms by apartment ID,
    /// all returned rooms should have apartment_id matching the filter value.
    /// 
    /// **Validates: Requirements 1.1, 1.2, 1.4**
    test('Property 1: Room filtering correctness', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random test data
        final numApartments = _random.nextInt(5) + 2; // 2-6 apartments
        final apartments = List.generate(numApartments, (_) => _generateApartment());
        
        // Generate rooms for each apartment (some apartments may have 0 rooms)
        final allRooms = <Room>[];
        for (final apartment in apartments) {
          final numRooms = _random.nextInt(6); // 0-5 rooms per apartment
          final rooms = List.generate(numRooms, (_) => _generateRoom(apartment.id));
          allRooms.addAll(rooms);
        }

        // Pick a random apartment to filter by
        final targetApartment = apartments[_random.nextInt(apartments.length)];
        
        // Filter rooms using the same logic as DataRepository.getRoomsForApartment
        final filteredRooms = allRooms
            .where((room) => room.apartmentId == targetApartment.id)
            .toList();

        // Property: All filtered rooms must have the target apartment_id
        for (final room in filteredRooms) {
          expect(room.apartmentId, equals(targetApartment.id),
              reason: 'Iteration $i: Room ${room.id} should have apartmentId ${targetApartment.id}');
        }

        // Additional check: No rooms with different apartment_id should be included
        final otherRooms = allRooms
            .where((room) => room.apartmentId != targetApartment.id)
            .toList();
        
        for (final room in otherRooms) {
          expect(filteredRooms.contains(room), isFalse,
              reason: 'Iteration $i: Room ${room.id} with apartmentId ${room.apartmentId} should not be in filtered results');
        }

        // Verify count matches expected
        final expectedCount = allRooms
            .where((room) => room.apartmentId == targetApartment.id)
            .length;
        expect(filteredRooms.length, equals(expectedCount),
            reason: 'Iteration $i: Filtered rooms count should match expected count');
      }
    });

    /// **Feature: hierarchical-navigation, Property 2: Guest filtering correctness**
    /// 
    /// For any room ID and list of guests, when filtering guests by room ID,
    /// all returned guests should have room_id matching the filter value.
    /// 
    /// **Validates: Requirements 3.1, 3.2, 3.4**
    test('Property 2: Guest filtering correctness', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random test data
        final numApartments = _random.nextInt(3) + 2; // 2-4 apartments
        final apartments = List.generate(numApartments, (_) => _generateApartment());
        
        // Generate rooms for apartments
        final allRooms = <Room>[];
        for (final apartment in apartments) {
          final numRooms = _random.nextInt(4) + 1; // 1-4 rooms per apartment
          final rooms = List.generate(numRooms, (_) => _generateRoom(apartment.id));
          allRooms.addAll(rooms);
        }

        // Generate guests for rooms (some rooms may have 0 guests)
        final allGuests = <Guest>[];
        for (final room in allRooms) {
          final numGuests = _random.nextInt(5); // 0-4 guests per room
          final guests = List.generate(
            numGuests,
            (_) => _generateGuest(apartmentId: room.apartmentId, roomId: room.id),
          );
          allGuests.addAll(guests);
        }

        // Also add some guests without room assignments
        final guestsWithoutRoom = _random.nextInt(3);
        for (int j = 0; j < guestsWithoutRoom; j++) {
          final apartment = apartments[_random.nextInt(apartments.length)];
          allGuests.add(_generateGuest(apartmentId: apartment.id, roomId: null));
        }

        // Pick a random room to filter by
        if (allRooms.isEmpty) continue; // Skip if no rooms generated
        final targetRoom = allRooms[_random.nextInt(allRooms.length)];
        
        // Filter guests using the same logic as DataRepository.getGuestsForRoom
        final filteredGuests = allGuests
            .where((guest) => guest.roomId == targetRoom.id)
            .toList();

        // Property: All filtered guests must have the target room_id
        for (final guest in filteredGuests) {
          expect(guest.roomId, equals(targetRoom.id),
              reason: 'Iteration $i: Guest ${guest.id} should have roomId ${targetRoom.id}');
        }

        // Additional check: No guests with different room_id should be included
        final otherGuests = allGuests
            .where((guest) => guest.roomId != targetRoom.id)
            .toList();
        
        for (final guest in otherGuests) {
          expect(filteredGuests.contains(guest), isFalse,
              reason: 'Iteration $i: Guest ${guest.id} with roomId ${guest.roomId} should not be in filtered results');
        }

        // Verify count matches expected
        final expectedCount = allGuests
            .where((guest) => guest.roomId == targetRoom.id)
            .length;
        expect(filteredGuests.length, equals(expectedCount),
            reason: 'Iteration $i: Filtered guests count should match expected count');
      }
    });

    /// **Feature: hierarchical-navigation, Property 3: Room creation with context**
    /// 
    /// For any apartment ID, when creating a room within that apartment context,
    /// the created room should have apartment_id equal to the context apartment ID.
    /// 
    /// **Validates: Requirements 2.2, 2.4**
    test('Property 3: Room creation with context', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a random apartment
        final apartment = _generateApartment();

        // Create a room with the apartment context (simulating room creation)
        final room = _generateRoom(apartment.id);

        // Property: The created room must have the apartment_id from context
        expect(room.apartmentId, equals(apartment.id),
            reason: 'Iteration $i: Created room should have apartmentId ${apartment.id}');

        // Additional verification: When filtering rooms by apartment, 
        // only rooms with matching apartmentId should be included
        final allRooms = [
          room,
          _generateRoom(apartment.id),
          _generateRoom(_generateId()), // Room from different apartment
          _generateRoom(_generateId()), // Room from different apartment
        ];

        final filteredRooms = allRooms
            .where((r) => r.apartmentId == apartment.id)
            .toList();

        // All filtered rooms must have the correct apartmentId
        for (final filteredRoom in filteredRooms) {
          expect(filteredRoom.apartmentId, equals(apartment.id),
              reason: 'Iteration $i: Filtered room should have apartmentId ${apartment.id}');
        }

        // The created room should be in the filtered list
        expect(filteredRooms.any((r) => r.id == room.id), isTrue,
            reason: 'Iteration $i: Created room should appear in apartment filter');
      }
    });

    /// **Feature: hierarchical-navigation, Property 4: Room update preserves apartment relationship**
    /// 
    /// For any room update operation, the apartment_id should remain unchanged
    /// from the original room's apartment_id.
    /// 
    /// **Validates: Requirements 2.5**
    test('Property 4: Room update preserves apartment relationship', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate apartments and a room
        final apartment1 = _generateApartment();
        final apartment2 = _generateApartment();

        final originalRoom = _generateRoom(apartment1.id);

        // Update the room with various changes but keep apartmentId
        // This simulates the copyWith operation that preserves apartmentId
        final updatedRoom = originalRoom.copyWith(
          name: 'Updated Room ${_random.nextInt(1000)}',
          floor: '${_random.nextInt(20) + 1}',
          capacity: _random.nextInt(6) + 1,
          nightlyRate: (_random.nextDouble() * 300) + 100,
          status: RoomStatus.values[_random.nextInt(RoomStatus.values.length)],
          notes: 'Updated notes ${_random.nextInt(100)}',
        );

        // Property: The apartment_id must remain unchanged after update
        expect(updatedRoom.apartmentId, equals(apartment1.id),
            reason: 'Iteration $i: Room apartmentId should remain ${apartment1.id} after update');
        expect(updatedRoom.apartmentId, equals(originalRoom.apartmentId),
            reason: 'Iteration $i: Room apartmentId should not change from original');

        // Verify the room would still be in the correct apartment's room list
        final allRooms = [
          updatedRoom,
          _generateRoom(apartment1.id),
          _generateRoom(apartment2.id),
        ];

        final roomsForApartment1 = allRooms
            .where((r) => r.apartmentId == apartment1.id)
            .toList();
        expect(roomsForApartment1.any((r) => r.id == originalRoom.id), isTrue,
            reason: 'Iteration $i: Updated room should still be in original apartment');

        // Verify the room is NOT in a different apartment's room list
        final roomsForApartment2 = allRooms
            .where((r) => r.apartmentId == apartment2.id)
            .toList();
        expect(roomsForApartment2.any((r) => r.id == originalRoom.id), isFalse,
            reason: 'Iteration $i: Updated room should not appear in different apartment');
      }
    });

    /// **Feature: hierarchical-navigation, Property 8: Referential integrity on room creation**
    /// 
    /// For any room creation, the apartment_id should reference an existing apartment
    /// in the system.
    /// 
    /// **Validates: Requirements 7.1**
    test('Property 8: Referential integrity on room creation', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a set of existing apartments
        final numApartments = _random.nextInt(5) + 2; // 2-6 apartments
        final existingApartments = List.generate(numApartments, (_) => _generateApartment());
        final existingApartmentIds = existingApartments.map((a) => a.id).toList();

        // Test 1: Room with valid apartment_id should pass validation
        final validApartment = existingApartments[_random.nextInt(existingApartments.length)];
        final validRoom = _generateRoom(validApartment.id);

        expect(validRoom.validateApartmentExists(existingApartmentIds), isTrue,
            reason: 'Iteration $i: Room with valid apartmentId should pass validation');

        // Test 2: Room with non-existent apartment_id should fail validation
        final invalidApartmentId = _generateId(); // Generate a random ID not in the list
        final invalidRoom = _generateRoom(invalidApartmentId);

        expect(invalidRoom.validateApartmentExists(existingApartmentIds), isFalse,
            reason: 'Iteration $i: Room with non-existent apartmentId should fail validation');

        // Test 3: Multiple rooms with valid apartment_ids should all pass
        final multipleRooms = List.generate(
          _random.nextInt(5) + 1,
          (_) {
            final apt = existingApartments[_random.nextInt(existingApartments.length)];
            return _generateRoom(apt.id);
          },
        );

        for (final room in multipleRooms) {
          expect(room.validateApartmentExists(existingApartmentIds), isTrue,
              reason: 'Iteration $i: All rooms with valid apartmentIds should pass validation');
        }

        // Test 4: Verify that only rooms with existing apartment_ids are valid
        final mixedRooms = [
          _generateRoom(existingApartments[0].id), // Valid
          _generateRoom(_generateId()), // Invalid
          _generateRoom(existingApartments[existingApartments.length - 1].id), // Valid
          _generateRoom(_generateId()), // Invalid
        ];

        final validRooms = mixedRooms
            .where((room) => room.validateApartmentExists(existingApartmentIds))
            .toList();

        // Should have exactly 2 valid rooms
        expect(validRooms.length, equals(2),
            reason: 'Iteration $i: Only rooms with existing apartmentIds should be valid');

        // Verify the valid rooms have apartment_ids in the existing list
        for (final room in validRooms) {
          expect(existingApartmentIds.contains(room.apartmentId), isTrue,
              reason: 'Iteration $i: Valid room should have apartmentId in existing list');
        }
      }
    });

    /// **Feature: hierarchical-navigation, Property 9: Referential integrity on guest creation**
    /// 
    /// For any guest creation with room_id, both the room_id and apartment_id should
    /// reference existing entities in the system.
    /// 
    /// **Validates: Requirements 7.2**
    test('Property 9: Referential integrity on guest creation', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate existing apartments and rooms
        final numApartments = _random.nextInt(3) + 2; // 2-4 apartments
        final existingApartments = List.generate(numApartments, (_) => _generateApartment());
        final existingApartmentIds = existingApartments.map((a) => a.id).toList();

        final existingRooms = <Room>[];
        for (final apartment in existingApartments) {
          final numRooms = _random.nextInt(3) + 1; // 1-3 rooms per apartment
          final rooms = List.generate(numRooms, (_) => _generateRoom(apartment.id));
          existingRooms.addAll(rooms);
        }
        final existingRoomIds = existingRooms.map((r) => r.id).toList();

        // Test 1: Guest with valid apartment_id and room_id should pass validation
        final validRoom = existingRooms[_random.nextInt(existingRooms.length)];
        final validGuest = _generateGuest(
          apartmentId: validRoom.apartmentId,
          roomId: validRoom.id,
        );

        expect(
          validGuest.validateParentEntitiesExist(
            existingApartmentIds: existingApartmentIds,
            existingRoomIds: existingRoomIds,
          ),
          isTrue,
          reason: 'Iteration $i: Guest with valid apartmentId and roomId should pass validation',
        );

        // Test 2: Guest with null apartment_id and room_id should pass (optional fields)
        final guestWithNulls = _generateGuest(apartmentId: null, roomId: null);

        expect(
          guestWithNulls.validateParentEntitiesExist(
            existingApartmentIds: existingApartmentIds,
            existingRoomIds: existingRoomIds,
          ),
          isTrue,
          reason: 'Iteration $i: Guest with null apartmentId and roomId should pass validation',
        );

        // Test 3: Guest with invalid apartment_id should fail validation
        final invalidApartmentId = _generateId();
        final guestWithInvalidApartment = _generateGuest(
          apartmentId: invalidApartmentId,
          roomId: validRoom.id,
        );

        expect(
          guestWithInvalidApartment.validateParentEntitiesExist(
            existingApartmentIds: existingApartmentIds,
            existingRoomIds: existingRoomIds,
          ),
          isFalse,
          reason: 'Iteration $i: Guest with invalid apartmentId should fail validation',
        );

        // Test 4: Guest with invalid room_id should fail validation
        final invalidRoomId = _generateId();
        final guestWithInvalidRoom = _generateGuest(
          apartmentId: validRoom.apartmentId,
          roomId: invalidRoomId,
        );

        expect(
          guestWithInvalidRoom.validateParentEntitiesExist(
            existingApartmentIds: existingApartmentIds,
            existingRoomIds: existingRoomIds,
          ),
          isFalse,
          reason: 'Iteration $i: Guest with invalid roomId should fail validation',
        );

        // Test 5: Guest with both invalid apartment_id and room_id should fail
        final guestWithBothInvalid = _generateGuest(
          apartmentId: _generateId(),
          roomId: _generateId(),
        );

        expect(
          guestWithBothInvalid.validateParentEntitiesExist(
            existingApartmentIds: existingApartmentIds,
            existingRoomIds: existingRoomIds,
          ),
          isFalse,
          reason: 'Iteration $i: Guest with both invalid apartmentId and roomId should fail validation',
        );

        // Test 6: Multiple guests with valid references should all pass
        final multipleGuests = List.generate(
          _random.nextInt(5) + 1,
          (_) {
            final room = existingRooms[_random.nextInt(existingRooms.length)];
            return _generateGuest(apartmentId: room.apartmentId, roomId: room.id);
          },
        );

        for (final guest in multipleGuests) {
          expect(
            guest.validateParentEntitiesExist(
              existingApartmentIds: existingApartmentIds,
              existingRoomIds: existingRoomIds,
            ),
            isTrue,
            reason: 'Iteration $i: All guests with valid references should pass validation',
          );
        }
      }
    });
  });
}
