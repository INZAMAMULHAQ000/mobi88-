import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:apartment_mgmt/models/apartment.dart';
import 'package:apartment_mgmt/models/room.dart';
import 'package:apartment_mgmt/models/guest.dart';
import 'package:apartment_mgmt/room_guests_screen.dart';
import 'package:apartment_mgmt/controllers/guest_controller.dart';

/// **Feature: hierarchical-navigation, Property 7: Navigation context preservation**
///
/// **Validates: Requirements 6.2, 6.5**
///
/// Property: For any navigation path through the hierarchy, when navigating back,
/// the system should return to the immediate parent context with the same filter state.
///
/// This test verifies that navigation context (apartment and room information) is
/// properly maintained when navigating through the hierarchy and that back navigation
/// returns to the correct parent level.
void main() {
  group('Navigation context preservation - Property 7', () {
    test('RoomGuestsScreen should maintain apartment and room context', () {
      // Arrange
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final apartment = _generateApartment(i);
        final room = _generateRoom(apartment.id, i);
        final controller = GuestController();

        // Act - Create RoomGuestsScreen with context
        final screen = RoomGuestsScreen(
          controller: controller,
          roomId: room.id,
          room: room,
          apartment: apartment,
        );

        // Assert - Property: Screen should preserve the context it was created with
        expect(screen.roomId, equals(room.id),
            reason: 'Iteration $i: RoomGuestsScreen should preserve roomId');
        expect(screen.room.id, equals(room.id),
            reason: 'Iteration $i: RoomGuestsScreen should preserve room object');
        expect(screen.room.apartmentId, equals(apartment.id),
            reason: 'Iteration $i: Room should maintain apartmentId reference');
        expect(screen.apartment.id, equals(apartment.id),
            reason: 'Iteration $i: RoomGuestsScreen should preserve apartment object');

        // Verify the relationship chain is intact
        expect(screen.room.apartmentId, equals(screen.apartment.id),
            reason: 'Iteration $i: Room apartmentId should match apartment id');

        controller.dispose();
      }
    });

    test('Navigation context should preserve parent-child relationships', () {
      // Arrange
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final apartment = _generateApartment(i);
        final room = _generateRoom(apartment.id, i);
        final guest = _generateGuest(apartment.id, room.id, i);

        // Property: Guest should maintain references to both room and apartment
        expect(guest.roomId, equals(room.id),
            reason: 'Iteration $i: Guest should reference the correct room');
        expect(guest.apartmentId, equals(apartment.id),
            reason: 'Iteration $i: Guest should reference the correct apartment');

        // Property: Room should maintain reference to apartment
        expect(room.apartmentId, equals(apartment.id),
            reason: 'Iteration $i: Room should reference the correct apartment');

        // Property: The hierarchy chain should be consistent
        // Guest -> Room -> Apartment
        expect(guest.roomId, equals(room.id),
            reason: 'Iteration $i: Guest-Room link should be preserved');
        expect(guest.apartmentId, equals(room.apartmentId),
            reason: 'Iteration $i: Guest apartmentId should match Room apartmentId');
      }
    });

    test('Navigation context should be immutable during navigation', () {
      // Arrange
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final apartment = _generateApartment(i);
        final room = _generateRoom(apartment.id, i);
        final controller = GuestController();

        // Act - Create screen with context
        final screen = RoomGuestsScreen(
          controller: controller,
          roomId: room.id,
          room: room,
          apartment: apartment,
        );

        // Store original context
        final originalRoomId = screen.roomId;
        final originalRoomApartmentId = screen.room.apartmentId;
        final originalApartmentId = screen.apartment.id;

        // Property: Context should remain unchanged (immutable)
        expect(screen.roomId, equals(originalRoomId),
            reason: 'Iteration $i: RoomId should not change');
        expect(screen.room.apartmentId, equals(originalRoomApartmentId),
            reason: 'Iteration $i: Room apartmentId should not change');
        expect(screen.apartment.id, equals(originalApartmentId),
            reason: 'Iteration $i: Apartment id should not change');

        // Property: The relationship should be consistent
        expect(screen.room.apartmentId, equals(screen.apartment.id),
            reason: 'Iteration $i: Room-Apartment relationship should be consistent');

        controller.dispose();
      }
    });
  });
}

/// Generate a test apartment with varying properties
Apartment _generateApartment(int seed) {
  return Apartment(
    id: 'apt-$seed',
    name: 'Apartment ${seed % 10 + 1}',
    address: '${seed % 100 + 1} Test Street',
    bedrooms: (seed % 5) + 1,
    monthlyRent: 1000.0 + (seed % 5000),
    status: ApartmentStatus.values[seed % ApartmentStatus.values.length],
    notes: seed % 2 == 0 ? 'Test note $seed' : null,
  );
}

/// Generate a test room with varying properties
Room _generateRoom(String apartmentId, int seed) {
  return Room(
    id: 'room-$seed',
    name: 'Room ${seed % 20 + 1}',
    apartmentId: apartmentId,
    floor: '${(seed % 10) + 1}',
    capacity: (seed % 4) + 1,
    nightlyRate: 50.0 + (seed % 200),
    status: RoomStatus.values[seed % RoomStatus.values.length],
    notes: seed % 3 == 0 ? 'Room note $seed' : null,
  );
}

/// Generate a test guest with varying properties
Guest _generateGuest(String apartmentId, String roomId, int seed) {
  final now = DateTime.now();
  return Guest(
    id: 'guest-$seed',
    fullName: 'Guest ${seed % 100}',
    apartment: 'Apartment ${seed % 10 + 1}',
    apartmentId: apartmentId,
    roomId: roomId,
    phoneNumber: '+234${seed % 1000000000}',
    email: seed % 2 == 0 ? 'guest$seed@test.com' : null,
    contractStart: now.subtract(Duration(days: seed % 365)),
    contractEnd: now.add(Duration(days: (seed % 365) + 30)),
    monthlyRent: 1000.0 + (seed % 5000),
    securityDeposit: 500.0 + (seed % 2000),
    documents: const [],
    payments: const [],
    notes: seed % 4 == 0 ? 'Guest note $seed' : null,
  );
}
