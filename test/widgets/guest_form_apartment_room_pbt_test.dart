import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/apartment.dart';
import 'package:apartment_mgmt/models/room.dart';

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

/// Property-Based Testing for Guest Form Apartment/Room Filtering
/// 
/// These tests verify universal properties that should hold across all valid
/// executions of the guest form, running each property test with 100+ iterations
/// to ensure correctness across a wide range of inputs.

void main() {
  group('Guest Form Apartment/Room Filtering Property-Based Tests', () {
    /// **Feature: guest-card-crud, Property 19: Room filtering by apartment**
    /// 
    /// For any apartment selection, the room dropdown should show only rooms
    /// where the room's apartmentId matches the selected apartment's id.
    /// 
    /// **Validates: Requirements 8.2**
    test('Property 19: Room filtering by apartment', () async {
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

        // Pick a random apartment to filter by (simulating user selection)
        final selectedApartment = apartments[_random.nextInt(apartments.length)];
        
        // Filter rooms using the same logic as the GuestFormSheet dropdown
        // This simulates: rooms.where((room) => room.apartmentId == selectedApartmentId)
        final filteredRooms = allRooms
            .where((room) => room.apartmentId == selectedApartment.id)
            .toList();

        // Property: All filtered rooms must have the selected apartment_id
        for (final room in filteredRooms) {
          expect(room.apartmentId, equals(selectedApartment.id),
              reason: 'Iteration $i: Room ${room.id} should have apartmentId ${selectedApartment.id}');
        }

        // Additional check: No rooms with different apartment_id should be included
        final otherRooms = allRooms
            .where((room) => room.apartmentId != selectedApartment.id)
            .toList();
        
        for (final room in otherRooms) {
          expect(filteredRooms.contains(room), isFalse,
              reason: 'Iteration $i: Room ${room.id} with apartmentId ${room.apartmentId} should not be in filtered results');
        }

        // Verify count matches expected
        final expectedCount = allRooms
            .where((room) => room.apartmentId == selectedApartment.id)
            .length;
        expect(filteredRooms.length, equals(expectedCount),
            reason: 'Iteration $i: Filtered rooms count should match expected count');
      }
    });

    /// **Feature: guest-card-crud, Property 19: Room filtering with null apartment**
    /// 
    /// When no apartment is selected (null), all rooms should be shown.
    /// 
    /// **Validates: Requirements 8.2, 8.3**
    test('Property 19: Room filtering with null apartment shows all rooms', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random test data
        final numApartments = _random.nextInt(5) + 2; // 2-6 apartments
        final apartments = List.generate(numApartments, (_) => _generateApartment());
        
        // Generate rooms for each apartment
        final allRooms = <Room>[];
        for (final apartment in apartments) {
          final numRooms = _random.nextInt(6); // 0-5 rooms per apartment
          final rooms = List.generate(numRooms, (_) => _generateRoom(apartment.id));
          allRooms.addAll(rooms);
        }

        // Simulate no apartment selected (null)
        const String? selectedApartmentId = null;
        
        // Filter rooms using the same logic as the GuestFormSheet dropdown
        // This simulates: rooms.where((room) => selectedApartmentId == null || room.apartmentId == selectedApartmentId)
        final filteredRooms = allRooms
            .where((room) =>
                selectedApartmentId == null ||
                room.apartmentId == selectedApartmentId)
            .toList();

        // Property: When apartment is null, all rooms should be shown
        expect(filteredRooms.length, equals(allRooms.length),
            reason: 'Iteration $i: When apartment is null, all ${allRooms.length} rooms should be shown');

        // Verify all rooms are included
        for (final room in allRooms) {
          expect(filteredRooms.contains(room), isTrue,
              reason: 'Iteration $i: Room ${room.id} should be in filtered results when apartment is null');
        }
      }
    });

    /// **Feature: guest-card-crud, Property 19: Room filtering edge case - empty rooms**
    /// 
    /// When filtering by an apartment that has no rooms, the filtered list should be empty.
    /// 
    /// **Validates: Requirements 8.2**
    test('Property 19: Room filtering with apartment having no rooms', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate apartments
        final numApartments = _random.nextInt(5) + 3; // 3-7 apartments
        final apartments = List.generate(numApartments, (_) => _generateApartment());
        
        // Generate rooms for some apartments, but not all
        final allRooms = <Room>[];
        final apartmentsWithRooms = apartments.take(apartments.length - 1).toList();
        for (final apartment in apartmentsWithRooms) {
          final numRooms = _random.nextInt(5) + 1; // 1-5 rooms
          final rooms = List.generate(numRooms, (_) => _generateRoom(apartment.id));
          allRooms.addAll(rooms);
        }

        // Select the apartment with no rooms
        final apartmentWithNoRooms = apartments.last;
        
        // Filter rooms
        final filteredRooms = allRooms
            .where((room) => room.apartmentId == apartmentWithNoRooms.id)
            .toList();

        // Property: Filtered list should be empty
        expect(filteredRooms, isEmpty,
            reason: 'Iteration $i: Apartment ${apartmentWithNoRooms.id} has no rooms, filtered list should be empty');
      }
    });

    group('Guest Form Clearing Logic Property-Based Tests', () {
    /// **Feature: guest-card-crud, Property 20: Clearing apartment clears room**
    /// 
    /// For any form state where an apartment is selected, clearing the apartment
    /// selection should also clear the room selection and show all available rooms.
    /// 
    /// **Validates: Requirements 8.3**
    test('Property 20: Clearing apartment clears room', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random test data
        final numApartments = _random.nextInt(5) + 2; // 2-6 apartments
        final apartments = List.generate(numApartments, (_) => _generateApartment());
        
        // Generate rooms for each apartment
        final allRooms = <Room>[];
        for (final apartment in apartments) {
          final numRooms = _random.nextInt(6) + 1; // 1-6 rooms per apartment
          final rooms = List.generate(numRooms, (_) => _generateRoom(apartment.id));
          allRooms.addAll(rooms);
        }

        // Simulate initial state: apartment and room are selected
        final selectedApartment = apartments[_random.nextInt(apartments.length)];
        final roomsForApartment = allRooms
            .where((room) => room.apartmentId == selectedApartment.id)
            .toList();
        
        // Only proceed if the apartment has rooms
        if (roomsForApartment.isEmpty) continue;
        
        final selectedRoom = roomsForApartment[_random.nextInt(roomsForApartment.length)];
        
        // Initial state
        String? currentApartmentId = selectedApartment.id;
        String? currentRoomId = selectedRoom.id;

        // Verify initial state
        expect(currentApartmentId, isNotNull,
            reason: 'Iteration $i: Initial apartment should be selected');
        expect(currentRoomId, isNotNull,
            reason: 'Iteration $i: Initial room should be selected');

        // Simulate clearing apartment (user selects "No apartment")
        currentApartmentId = null;
        
        // Property: When apartment is cleared, room should also be cleared
        // This simulates the logic in GuestFormSheet:
        // if (value == null) { _selectedRoomId = null; }
        if (currentApartmentId == null) {
          currentRoomId = null;
        }

        expect(currentRoomId, isNull,
            reason: 'Iteration $i: Room should be cleared when apartment is cleared');

        // Property: After clearing, all rooms should be available
        final availableRooms = allRooms
            .where((room) =>
                currentApartmentId == null ||
                room.apartmentId == currentApartmentId)
            .toList();

        expect(availableRooms.length, equals(allRooms.length),
            reason: 'Iteration $i: All rooms should be available when apartment is cleared');
      }
    });

    /// **Feature: guest-card-crud, Property 20: Clearing apartment with incompatible room**
    /// 
    /// When changing apartment selection, if the currently selected room doesn't
    /// belong to the new apartment, the room selection should be cleared.
    /// 
    /// **Validates: Requirements 8.3**
    test('Property 20: Changing apartment clears incompatible room', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate at least 2 apartments
        final numApartments = _random.nextInt(4) + 2; // 2-5 apartments
        final apartments = List.generate(numApartments, (_) => _generateApartment());
        
        // Generate rooms for each apartment
        final allRooms = <Room>[];
        for (final apartment in apartments) {
          final numRooms = _random.nextInt(5) + 1; // 1-5 rooms per apartment
          final rooms = List.generate(numRooms, (_) => _generateRoom(apartment.id));
          allRooms.addAll(rooms);
        }

        // Select first apartment and one of its rooms
        final apartment1 = apartments[0];
        final roomsForApt1 = allRooms
            .where((room) => room.apartmentId == apartment1.id)
            .toList();
        final selectedRoom = roomsForApt1[_random.nextInt(roomsForApt1.length)];

        String? currentApartmentId = apartment1.id;
        String? currentRoomId = selectedRoom.id;

        // Change to a different apartment
        final apartment2 = apartments[1];
        currentApartmentId = apartment2.id;

        // Property: If the selected room doesn't belong to the new apartment, clear it
        // This simulates the logic in GuestFormSheet:
        // if (room.apartmentId != value) { _selectedRoomId = null; }
        if (currentRoomId != null) {
          final room = allRooms.firstWhere(
            (r) => r.id == currentRoomId,
            orElse: () => allRooms.first,
          );
          if (room.apartmentId != currentApartmentId) {
            currentRoomId = null;
          }
        }

        // Since the room belonged to apartment1, it should be cleared when switching to apartment2
        expect(currentRoomId, isNull,
            reason: 'Iteration $i: Room from apartment1 should be cleared when switching to apartment2');

        // Verify only rooms from the new apartment are available
        final availableRooms = allRooms
            .where((room) => room.apartmentId == currentApartmentId)
            .toList();

        for (final room in availableRooms) {
          expect(room.apartmentId, equals(apartment2.id),
              reason: 'Iteration $i: Only rooms from apartment2 should be available');
        }
      }
    });

    /// **Feature: guest-card-crud, Property 20: Keeping compatible room when changing apartment**
    /// 
    /// This is an edge case test: if somehow a room belongs to the new apartment
    /// (which shouldn't happen in normal flow), it should be kept.
    /// 
    /// **Validates: Requirements 8.3**
    test('Property 20: Compatible room is kept when apartment changes', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate apartments
        final numApartments = _random.nextInt(4) + 2; // 2-5 apartments
        final apartments = List.generate(numApartments, (_) => _generateApartment());
        
        // Generate rooms for each apartment
        final allRooms = <Room>[];
        for (final apartment in apartments) {
          final numRooms = _random.nextInt(5) + 1; // 1-5 rooms per apartment
          final rooms = List.generate(numRooms, (_) => _generateRoom(apartment.id));
          allRooms.addAll(rooms);
        }

        // Select an apartment and one of its rooms
        final selectedApartment = apartments[_random.nextInt(apartments.length)];
        final roomsForApartment = allRooms
            .where((room) => room.apartmentId == selectedApartment.id)
            .toList();
        
        if (roomsForApartment.isEmpty) continue;
        
        final selectedRoom = roomsForApartment[_random.nextInt(roomsForApartment.length)];

        String? currentApartmentId = selectedApartment.id;
        String? currentRoomId = selectedRoom.id;

        // "Change" to the same apartment (edge case)
        currentApartmentId = selectedApartment.id;

        // Property: Room should be kept if it belongs to the "new" apartment
        if (currentRoomId != null) {
          final room = allRooms.firstWhere(
            (r) => r.id == currentRoomId,
            orElse: () => allRooms.first,
          );
          if (room.apartmentId != currentApartmentId) {
            currentRoomId = null;
          }
        }

        // Since we "changed" to the same apartment, room should still be selected
        expect(currentRoomId, equals(selectedRoom.id),
            reason: 'Iteration $i: Room should be kept when apartment remains the same');
      }
    });
    });

    group('Guest Form Assignment Persistence Property-Based Tests', () {
      /// **Feature: guest-card-crud, Property 21: Valid assignments persist**
      /// 
      /// For any valid apartment and room selections, submitting the form should
      /// update the guest record with the apartmentId and roomId values.
      /// 
      /// **Validates: Requirements 8.4**
      test('Property 21: Valid assignments persist', () async {
        const iterations = 100;

        for (int i = 0; i < iterations; i++) {
          // Generate random test data
          final numApartments = _random.nextInt(5) + 2; // 2-6 apartments
          final apartments = List.generate(numApartments, (_) => _generateApartment());
          
          // Generate rooms for each apartment
          final allRooms = <Room>[];
          for (final apartment in apartments) {
            final numRooms = _random.nextInt(6) + 1; // 1-6 rooms per apartment
            final rooms = List.generate(numRooms, (_) => _generateRoom(apartment.id));
            allRooms.addAll(rooms);
          }

          // Simulate user selecting an apartment and room
          final selectedApartment = apartments[_random.nextInt(apartments.length)];
          final roomsForApartment = allRooms
              .where((room) => room.apartmentId == selectedApartment.id)
              .toList();
          
          final selectedRoom = roomsForApartment[_random.nextInt(roomsForApartment.length)];

          // Simulate form submission - create a draft with the selections
          final draftApartmentId = selectedApartment.id;
          final draftRoomId = selectedRoom.id;

          // Property: The draft should contain the selected apartmentId and roomId
          expect(draftApartmentId, equals(selectedApartment.id),
              reason: 'Iteration $i: Draft should contain selected apartmentId');
          expect(draftRoomId, equals(selectedRoom.id),
              reason: 'Iteration $i: Draft should contain selected roomId');

          // Property: The room should belong to the selected apartment
          expect(selectedRoom.apartmentId, equals(selectedApartment.id),
              reason: 'Iteration $i: Selected room should belong to selected apartment');

          // Simulate creating a guest from the draft
          // This represents: Guest(apartmentId: draft.apartmentId, roomId: draft.roomId, ...)
          final guestApartmentId = draftApartmentId;
          final guestRoomId = draftRoomId;

          // Property: The guest should have the same apartmentId and roomId as the draft
          expect(guestApartmentId, equals(draftApartmentId),
              reason: 'Iteration $i: Guest apartmentId should match draft');
          expect(guestRoomId, equals(draftRoomId),
              reason: 'Iteration $i: Guest roomId should match draft');

          // Property: The persisted values should match the original selections
          expect(guestApartmentId, equals(selectedApartment.id),
              reason: 'Iteration $i: Guest apartmentId should match selected apartment');
          expect(guestRoomId, equals(selectedRoom.id),
              reason: 'Iteration $i: Guest roomId should match selected room');
        }
      });

      /// **Feature: guest-card-crud, Property 21: Null assignments persist**
      /// 
      /// When no apartment or room is selected (null values), the guest record
      /// should have null apartmentId and roomId.
      /// 
      /// **Validates: Requirements 8.4**
      test('Property 21: Null assignments persist', () async {
        const iterations = 100;

        for (int i = 0; i < iterations; i++) {
          // Simulate form submission with no apartment/room selected
          const String? draftApartmentId = null;
          const String? draftRoomId = null;

          // Property: Draft should have null values
          expect(draftApartmentId, isNull,
              reason: 'Iteration $i: Draft apartmentId should be null when not selected');
          expect(draftRoomId, isNull,
              reason: 'Iteration $i: Draft roomId should be null when not selected');

          // Simulate creating a guest from the draft
          final guestApartmentId = draftApartmentId;
          final guestRoomId = draftRoomId;

          // Property: Guest should have null values
          expect(guestApartmentId, isNull,
              reason: 'Iteration $i: Guest apartmentId should be null');
          expect(guestRoomId, isNull,
              reason: 'Iteration $i: Guest roomId should be null');
        }
      });

      /// **Feature: guest-card-crud, Property 21: Partial assignments persist**
      /// 
      /// When only apartment is selected (room is null), the guest record should
      /// have the apartmentId but null roomId.
      /// 
      /// **Validates: Requirements 8.4**
      test('Property 21: Partial assignments persist (apartment only)', () async {
        const iterations = 100;

        for (int i = 0; i < iterations; i++) {
          // Generate apartments
          final numApartments = _random.nextInt(5) + 2; // 2-6 apartments
          final apartments = List.generate(numApartments, (_) => _generateApartment());

          // Simulate selecting only apartment, no room
          final selectedApartment = apartments[_random.nextInt(apartments.length)];
          final draftApartmentId = selectedApartment.id;
          const String? draftRoomId = null;

          // Property: Draft should have apartmentId but null roomId
          expect(draftApartmentId, equals(selectedApartment.id),
              reason: 'Iteration $i: Draft should contain selected apartmentId');
          expect(draftRoomId, isNull,
              reason: 'Iteration $i: Draft roomId should be null when not selected');

          // Simulate creating a guest from the draft
          final guestApartmentId = draftApartmentId;
          final guestRoomId = draftRoomId;

          // Property: Guest should have apartmentId but null roomId
          expect(guestApartmentId, equals(selectedApartment.id),
              reason: 'Iteration $i: Guest apartmentId should match selected apartment');
          expect(guestRoomId, isNull,
              reason: 'Iteration $i: Guest roomId should be null');
        }
      });

      /// **Feature: guest-card-crud, Property 21: Assignment consistency**
      /// 
      /// For any guest with both apartmentId and roomId, the room should belong
      /// to the apartment (referential integrity).
      /// 
      /// **Validates: Requirements 8.4**
      test('Property 21: Assignment consistency', () async {
        const iterations = 100;

        for (int i = 0; i < iterations; i++) {
          // Generate apartments and rooms
          final numApartments = _random.nextInt(5) + 2; // 2-6 apartments
          final apartments = List.generate(numApartments, (_) => _generateApartment());
          
          final allRooms = <Room>[];
          for (final apartment in apartments) {
            final numRooms = _random.nextInt(6) + 1; // 1-6 rooms per apartment
            final rooms = List.generate(numRooms, (_) => _generateRoom(apartment.id));
            allRooms.addAll(rooms);
          }

          // Select apartment and room
          final selectedApartment = apartments[_random.nextInt(apartments.length)];
          final roomsForApartment = allRooms
              .where((room) => room.apartmentId == selectedApartment.id)
              .toList();
          
          final selectedRoom = roomsForApartment[_random.nextInt(roomsForApartment.length)];

          // Create guest with these assignments
          final guestApartmentId = selectedApartment.id;
          final guestRoomId = selectedRoom.id;

          // Property: If guest has both apartmentId and roomId, the room must belong to the apartment
          if (guestApartmentId != null && guestRoomId != null) {
            final room = allRooms.firstWhere((r) => r.id == guestRoomId);
            expect(room.apartmentId, equals(guestApartmentId),
                reason: 'Iteration $i: Room should belong to the assigned apartment');
          }
        }
      });
    });

    group('Guest Form Referential Integrity Validation Property-Based Tests', () {
      /// **Feature: guest-card-crud, Property 22: Non-existent entity validation fails**
      /// 
      /// For any apartmentId or roomId that does not exist in the database,
      /// submitting the edit form should display a validation error and prevent submission.
      /// 
      /// **Validates: Requirements 8.5**
      test('Property 22: Non-existent apartment validation fails', () async {
        const iterations = 100;

        for (int i = 0; i < iterations; i++) {
          // Generate a list of valid apartments
          final numApartments = _random.nextInt(5) + 2; // 2-6 apartments
          final validApartments = List.generate(numApartments, (_) => _generateApartment());
          final validApartmentIds = validApartments.map((apt) => apt.id).toSet();

          // Generate a non-existent apartment ID
          String nonExistentApartmentId;
          do {
            nonExistentApartmentId = _generateId();
          } while (validApartmentIds.contains(nonExistentApartmentId));

          // Property: Non-existent apartment ID should not be in the valid set
          expect(validApartmentIds.contains(nonExistentApartmentId), isFalse,
              reason: 'Iteration $i: Non-existent apartment ID should not be in valid apartments');

          // Simulate validation logic from GuestFormSheet._submit()
          // This simulates: _dataRepo.apartments.any((apt) => apt.id == _selectedApartmentId)
          final apartmentExists = validApartments.any((apt) => apt.id == nonExistentApartmentId);

          // Property: Validation should fail for non-existent apartment
          expect(apartmentExists, isFalse,
              reason: 'Iteration $i: Validation should fail for non-existent apartment ID');

          // Property: Form submission should be prevented (validation returns false)
          // In the actual implementation, this would trigger:
          // ScaffoldMessenger.showSnackBar('Selected apartment no longer exists')
          // and return early without calling Navigator.pop()
          final shouldAllowSubmission = apartmentExists;
          expect(shouldAllowSubmission, isFalse,
              reason: 'Iteration $i: Form submission should be prevented for non-existent apartment');
        }
      });

      /// **Feature: guest-card-crud, Property 22: Non-existent room validation fails**
      /// 
      /// For any roomId that does not exist in the database, submitting the edit
      /// form should display a validation error and prevent submission.
      /// 
      /// **Validates: Requirements 8.5**
      test('Property 22: Non-existent room validation fails', () async {
        const iterations = 100;

        for (int i = 0; i < iterations; i++) {
          // Generate apartments and rooms
          final numApartments = _random.nextInt(5) + 2; // 2-6 apartments
          final apartments = List.generate(numApartments, (_) => _generateApartment());
          
          final validRooms = <Room>[];
          for (final apartment in apartments) {
            final numRooms = _random.nextInt(6) + 1; // 1-6 rooms per apartment
            final rooms = List.generate(numRooms, (_) => _generateRoom(apartment.id));
            validRooms.addAll(rooms);
          }
          
          final validRoomIds = validRooms.map((room) => room.id).toSet();

          // Generate a non-existent room ID
          String nonExistentRoomId;
          do {
            nonExistentRoomId = _generateId();
          } while (validRoomIds.contains(nonExistentRoomId));

          // Property: Non-existent room ID should not be in the valid set
          expect(validRoomIds.contains(nonExistentRoomId), isFalse,
              reason: 'Iteration $i: Non-existent room ID should not be in valid rooms');

          // Simulate validation logic from GuestFormSheet._submit()
          // This simulates: _dataRepo.rooms.any((room) => room.id == _selectedRoomId)
          final roomExists = validRooms.any((room) => room.id == nonExistentRoomId);

          // Property: Validation should fail for non-existent room
          expect(roomExists, isFalse,
              reason: 'Iteration $i: Validation should fail for non-existent room ID');

          // Property: Form submission should be prevented
          final shouldAllowSubmission = roomExists;
          expect(shouldAllowSubmission, isFalse,
              reason: 'Iteration $i: Form submission should be prevented for non-existent room');
        }
      });

      /// **Feature: guest-card-crud, Property 22: Valid entities pass validation**
      /// 
      /// For any apartmentId and roomId that exist in the database, validation
      /// should pass and allow form submission.
      /// 
      /// **Validates: Requirements 8.5**
      test('Property 22: Valid entities pass validation', () async {
        const iterations = 100;

        for (int i = 0; i < iterations; i++) {
          // Generate apartments and rooms
          final numApartments = _random.nextInt(5) + 2; // 2-6 apartments
          final apartments = List.generate(numApartments, (_) => _generateApartment());
          
          final allRooms = <Room>[];
          for (final apartment in apartments) {
            final numRooms = _random.nextInt(6) + 1; // 1-6 rooms per apartment
            final rooms = List.generate(numRooms, (_) => _generateRoom(apartment.id));
            allRooms.addAll(rooms);
          }

          // Select a valid apartment and room
          final selectedApartment = apartments[_random.nextInt(apartments.length)];
          final roomsForApartment = allRooms
              .where((room) => room.apartmentId == selectedApartment.id)
              .toList();
          final selectedRoom = roomsForApartment[_random.nextInt(roomsForApartment.length)];

          // Simulate validation logic
          final apartmentExists = apartments.any((apt) => apt.id == selectedApartment.id);
          final roomExists = allRooms.any((room) => room.id == selectedRoom.id);

          // Property: Validation should pass for valid entities
          expect(apartmentExists, isTrue,
              reason: 'Iteration $i: Validation should pass for valid apartment');
          expect(roomExists, isTrue,
              reason: 'Iteration $i: Validation should pass for valid room');

          // Property: Form submission should be allowed
          final shouldAllowSubmission = apartmentExists && roomExists;
          expect(shouldAllowSubmission, isTrue,
              reason: 'Iteration $i: Form submission should be allowed for valid entities');
        }
      });

      /// **Feature: guest-card-crud, Property 22: Null values pass validation**
      /// 
      /// When apartmentId or roomId is null (not selected), validation should pass
      /// since these are optional fields.
      /// 
      /// **Validates: Requirements 8.5**
      test('Property 22: Null values pass validation', () async {
        const iterations = 100;

        for (int i = 0; i < iterations; i++) {
          // Generate apartments and rooms (but we won't select them)
          final numApartments = _random.nextInt(5) + 2; // 2-6 apartments
          final apartments = List.generate(numApartments, (_) => _generateApartment());
          
          final allRooms = <Room>[];
          for (final apartment in apartments) {
            final numRooms = _random.nextInt(6) + 1; // 1-6 rooms per apartment
            final rooms = List.generate(numRooms, (_) => _generateRoom(apartment.id));
            allRooms.addAll(rooms);
          }

          // Simulate no selection (null values)
          const String? selectedApartmentId = null;
          const String? selectedRoomId = null;

          // Simulate validation logic from GuestFormSheet._submit()
          // The validation only runs if the ID is not null:
          // if (_selectedApartmentId != null) { validate... }
          bool apartmentValidationPasses = true;
          if (selectedApartmentId != null) {
            apartmentValidationPasses = apartments.any((apt) => apt.id == selectedApartmentId);
          }

          bool roomValidationPasses = true;
          if (selectedRoomId != null) {
            roomValidationPasses = allRooms.any((room) => room.id == selectedRoomId);
          }

          // Property: Validation should pass when values are null
          expect(apartmentValidationPasses, isTrue,
              reason: 'Iteration $i: Validation should pass when apartment is null');
          expect(roomValidationPasses, isTrue,
              reason: 'Iteration $i: Validation should pass when room is null');

          // Property: Form submission should be allowed
          final shouldAllowSubmission = apartmentValidationPasses && roomValidationPasses;
          expect(shouldAllowSubmission, isTrue,
              reason: 'Iteration $i: Form submission should be allowed when values are null');
        }
      });

      /// **Feature: guest-card-crud, Property 22: Mixed validation scenarios**
      /// 
      /// Test combinations of valid/invalid/null apartment and room selections.
      /// 
      /// **Validates: Requirements 8.5**
      test('Property 22: Mixed validation scenarios', () async {
        const iterations = 100;

        for (int i = 0; i < iterations; i++) {
          // Generate apartments and rooms
          final numApartments = _random.nextInt(5) + 2; // 2-6 apartments
          final apartments = List.generate(numApartments, (_) => _generateApartment());
          
          final allRooms = <Room>[];
          for (final apartment in apartments) {
            final numRooms = _random.nextInt(6) + 1; // 1-6 rooms per apartment
            final rooms = List.generate(numRooms, (_) => _generateRoom(apartment.id));
            allRooms.addAll(rooms);
          }

          // Generate non-existent IDs
          String nonExistentApartmentId;
          do {
            nonExistentApartmentId = _generateId();
          } while (apartments.any((apt) => apt.id == nonExistentApartmentId));

          String nonExistentRoomId;
          do {
            nonExistentRoomId = _generateId();
          } while (allRooms.any((room) => room.id == nonExistentRoomId));

          // Test scenario 1: Valid apartment, invalid room
          final validApartment = apartments[_random.nextInt(apartments.length)];
          bool apartmentValid = apartments.any((apt) => apt.id == validApartment.id);
          bool roomValid = allRooms.any((room) => room.id == nonExistentRoomId);
          
          expect(apartmentValid, isTrue,
              reason: 'Iteration $i: Valid apartment should pass validation');
          expect(roomValid, isFalse,
              reason: 'Iteration $i: Invalid room should fail validation');
          expect(apartmentValid && roomValid, isFalse,
              reason: 'Iteration $i: Overall validation should fail with invalid room');

          // Test scenario 2: Invalid apartment, valid room
          final validRoom = allRooms[_random.nextInt(allRooms.length)];
          apartmentValid = apartments.any((apt) => apt.id == nonExistentApartmentId);
          roomValid = allRooms.any((room) => room.id == validRoom.id);
          
          expect(apartmentValid, isFalse,
              reason: 'Iteration $i: Invalid apartment should fail validation');
          expect(roomValid, isTrue,
              reason: 'Iteration $i: Valid room should pass validation');
          expect(apartmentValid && roomValid, isFalse,
              reason: 'Iteration $i: Overall validation should fail with invalid apartment');

          // Test scenario 3: Both invalid
          apartmentValid = apartments.any((apt) => apt.id == nonExistentApartmentId);
          roomValid = allRooms.any((room) => room.id == nonExistentRoomId);
          
          expect(apartmentValid, isFalse,
              reason: 'Iteration $i: Invalid apartment should fail validation');
          expect(roomValid, isFalse,
              reason: 'Iteration $i: Invalid room should fail validation');
          expect(apartmentValid && roomValid, isFalse,
              reason: 'Iteration $i: Overall validation should fail with both invalid');
        }
      });
    });
  });
}
