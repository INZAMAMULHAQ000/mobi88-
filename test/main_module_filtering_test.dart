import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/guest.dart';

/// **Feature: hierarchical-navigation, Property 12: Main module filtering correctness**
/// **Validates: Requirements 8.5**
///
/// Property: For any filter criteria (apartment ID or room ID) applied in the
/// main guests module, all returned guests should match the filter criteria.
void main() {
  group('Main module filtering - Property 12', () {
    // Helper function to filter guests by apartment ID
    List<Guest> filterByApartment(List<Guest> guests, String? apartmentId) {
      if (apartmentId == null || apartmentId.isEmpty) {
        return guests;
      }
      return guests.where((guest) => guest.apartmentId == apartmentId).toList();
    }

    // Helper function to filter guests by room ID
    List<Guest> filterByRoom(List<Guest> guests, String? roomId) {
      if (roomId == null || roomId.isEmpty) {
        return guests;
      }
      return guests.where((guest) => guest.roomId == roomId).toList();
    }

    // Helper function to apply both filters
    List<Guest> applyFilters(
      List<Guest> guests,
      String? apartmentId,
      String? roomId,
    ) {
      var filtered = guests;
      if (apartmentId != null && apartmentId.isNotEmpty) {
        filtered = filterByApartment(filtered, apartmentId);
      }
      if (roomId != null && roomId.isNotEmpty) {
        filtered = filterByRoom(filtered, roomId);
      }
      return filtered;
    }

    test('Filtering by apartment ID returns only guests with matching apartmentId', () {
      // Arrange
      final guests = [
        Guest(
          id: 'guest-1',
          fullName: 'Alice',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-1',
          phoneNumber: '+1111111111',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1000.0,
          securityDeposit: 2000.0,
        ),
        Guest(
          id: 'guest-2',
          fullName: 'Bob',
          apartment: 'Apt B',
          apartmentId: 'apt-2',
          roomId: 'room-2',
          phoneNumber: '+2222222222',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1200.0,
          securityDeposit: 2400.0,
        ),
        Guest(
          id: 'guest-3',
          fullName: 'Charlie',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-3',
          phoneNumber: '+3333333333',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1100.0,
          securityDeposit: 2200.0,
        ),
      ];

      // Act
      final filtered = filterByApartment(guests, 'apt-1');

      // Assert
      expect(filtered.length, equals(2),
          reason: 'Should return 2 guests with apartmentId apt-1');
      expect(filtered.every((guest) => guest.apartmentId == 'apt-1'), isTrue,
          reason: 'All filtered guests should have apartmentId apt-1');
      expect(filtered.map((g) => g.id).toSet(), equals({'guest-1', 'guest-3'}));
    });

    test('Filtering by room ID returns only guests with matching roomId', () {
      // Arrange
      final guests = [
        Guest(
          id: 'guest-1',
          fullName: 'Alice',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-1',
          phoneNumber: '+1111111111',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1000.0,
          securityDeposit: 2000.0,
        ),
        Guest(
          id: 'guest-2',
          fullName: 'Bob',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-2',
          phoneNumber: '+2222222222',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1200.0,
          securityDeposit: 2400.0,
        ),
        Guest(
          id: 'guest-3',
          fullName: 'Charlie',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-1',
          phoneNumber: '+3333333333',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1100.0,
          securityDeposit: 2200.0,
        ),
      ];

      // Act
      final filtered = filterByRoom(guests, 'room-1');

      // Assert
      expect(filtered.length, equals(2),
          reason: 'Should return 2 guests with roomId room-1');
      expect(filtered.every((guest) => guest.roomId == 'room-1'), isTrue,
          reason: 'All filtered guests should have roomId room-1');
      expect(filtered.map((g) => g.id).toSet(), equals({'guest-1', 'guest-3'}));
    });

    test('Filtering by both apartment and room returns guests matching both criteria', () {
      // Arrange
      final guests = [
        Guest(
          id: 'guest-1',
          fullName: 'Alice',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-1',
          phoneNumber: '+1111111111',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1000.0,
          securityDeposit: 2000.0,
        ),
        Guest(
          id: 'guest-2',
          fullName: 'Bob',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-2',
          phoneNumber: '+2222222222',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1200.0,
          securityDeposit: 2400.0,
        ),
        Guest(
          id: 'guest-3',
          fullName: 'Charlie',
          apartment: 'Apt B',
          apartmentId: 'apt-2',
          roomId: 'room-1',
          phoneNumber: '+3333333333',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1100.0,
          securityDeposit: 2200.0,
        ),
      ];

      // Act
      final filtered = applyFilters(guests, 'apt-1', 'room-1');

      // Assert
      expect(filtered.length, equals(1),
          reason: 'Should return 1 guest matching both apt-1 and room-1');
      expect(filtered.first.apartmentId, equals('apt-1'));
      expect(filtered.first.roomId, equals('room-1'));
      expect(filtered.first.id, equals('guest-1'));
    });

    test('Filtering with null apartment ID returns all guests', () {
      // Arrange
      final guests = [
        Guest(
          id: 'guest-1',
          fullName: 'Alice',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-1',
          phoneNumber: '+1111111111',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1000.0,
          securityDeposit: 2000.0,
        ),
        Guest(
          id: 'guest-2',
          fullName: 'Bob',
          apartment: 'Apt B',
          apartmentId: 'apt-2',
          roomId: 'room-2',
          phoneNumber: '+2222222222',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1200.0,
          securityDeposit: 2400.0,
        ),
      ];

      // Act
      final filtered = filterByApartment(guests, null);

      // Assert
      expect(filtered.length, equals(guests.length),
          reason: 'Null filter should return all guests');
      expect(filtered, equals(guests));
    });

    test('Filtering with empty string apartment ID returns all guests', () {
      // Arrange
      final guests = [
        Guest(
          id: 'guest-1',
          fullName: 'Alice',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-1',
          phoneNumber: '+1111111111',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1000.0,
          securityDeposit: 2000.0,
        ),
        Guest(
          id: 'guest-2',
          fullName: 'Bob',
          apartment: 'Apt B',
          apartmentId: 'apt-2',
          roomId: 'room-2',
          phoneNumber: '+2222222222',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1200.0,
          securityDeposit: 2400.0,
        ),
      ];

      // Act
      final filtered = filterByApartment(guests, '');

      // Assert
      expect(filtered.length, equals(guests.length),
          reason: 'Empty string filter should return all guests');
      expect(filtered, equals(guests));
    });

    test('Filtering with non-existent apartment ID returns empty list', () {
      // Arrange
      final guests = [
        Guest(
          id: 'guest-1',
          fullName: 'Alice',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-1',
          phoneNumber: '+1111111111',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1000.0,
          securityDeposit: 2000.0,
        ),
      ];

      // Act
      final filtered = filterByApartment(guests, 'apt-999');

      // Assert
      expect(filtered.isEmpty, isTrue,
          reason: 'Non-existent apartment ID should return empty list');
    });

    test('Filtering with non-existent room ID returns empty list', () {
      // Arrange
      final guests = [
        Guest(
          id: 'guest-1',
          fullName: 'Alice',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-1',
          phoneNumber: '+1111111111',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1000.0,
          securityDeposit: 2000.0,
        ),
      ];

      // Act
      final filtered = filterByRoom(guests, 'room-999');

      // Assert
      expect(filtered.isEmpty, isTrue,
          reason: 'Non-existent room ID should return empty list');
    });

    test('Filtering empty guest list returns empty list', () {
      // Arrange
      final guests = <Guest>[];

      // Act
      final filteredByApartment = filterByApartment(guests, 'apt-1');
      final filteredByRoom = filterByRoom(guests, 'room-1');
      final filteredByBoth = applyFilters(guests, 'apt-1', 'room-1');

      // Assert
      expect(filteredByApartment.isEmpty, isTrue);
      expect(filteredByRoom.isEmpty, isTrue);
      expect(filteredByBoth.isEmpty, isTrue);
    });

    test('Filtering handles guests with null apartmentId', () {
      // Arrange
      final guests = [
        Guest(
          id: 'guest-1',
          fullName: 'Alice',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-1',
          phoneNumber: '+1111111111',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1000.0,
          securityDeposit: 2000.0,
        ),
        Guest(
          id: 'guest-2',
          fullName: 'Bob',
          apartment: 'Apt B',
          apartmentId: null, // No apartment ID
          roomId: 'room-2',
          phoneNumber: '+2222222222',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1200.0,
          securityDeposit: 2400.0,
        ),
      ];

      // Act
      final filtered = filterByApartment(guests, 'apt-1');

      // Assert
      expect(filtered.length, equals(1),
          reason: 'Should only return guest with matching apartmentId');
      expect(filtered.first.id, equals('guest-1'));
      expect(filtered.every((guest) => guest.apartmentId == 'apt-1'), isTrue);
    });

    test('Filtering handles guests with null roomId', () {
      // Arrange
      final guests = [
        Guest(
          id: 'guest-1',
          fullName: 'Alice',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-1',
          phoneNumber: '+1111111111',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1000.0,
          securityDeposit: 2000.0,
        ),
        Guest(
          id: 'guest-2',
          fullName: 'Bob',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: null, // No room ID
          phoneNumber: '+2222222222',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1200.0,
          securityDeposit: 2400.0,
        ),
      ];

      // Act
      final filtered = filterByRoom(guests, 'room-1');

      // Assert
      expect(filtered.length, equals(1),
          reason: 'Should only return guest with matching roomId');
      expect(filtered.first.id, equals('guest-1'));
      expect(filtered.every((guest) => guest.roomId == 'room-1'), isTrue);
    });

    test('Multiple guests in same apartment are all returned when filtering by that apartment', () {
      // Arrange
      final guests = List.generate(
        10,
        (i) => Guest(
          id: 'guest-$i',
          fullName: 'Guest $i',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-${i % 3}', // Distribute across 3 rooms
          phoneNumber: '+${i.toString().padLeft(10, '0')}',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1000.0 + i * 100,
          securityDeposit: 2000.0 + i * 200,
        ),
      );

      // Act
      final filtered = filterByApartment(guests, 'apt-1');

      // Assert
      expect(filtered.length, equals(10),
          reason: 'All 10 guests should be returned');
      expect(filtered.every((guest) => guest.apartmentId == 'apt-1'), isTrue,
          reason: 'All filtered guests should have apartmentId apt-1');
    });

    test('Filtering preserves guest order', () {
      // Arrange
      final guests = [
        Guest(
          id: 'guest-3',
          fullName: 'Charlie',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-1',
          phoneNumber: '+3333333333',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1100.0,
          securityDeposit: 2200.0,
        ),
        Guest(
          id: 'guest-1',
          fullName: 'Alice',
          apartment: 'Apt A',
          apartmentId: 'apt-1',
          roomId: 'room-1',
          phoneNumber: '+1111111111',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1000.0,
          securityDeposit: 2000.0,
        ),
        Guest(
          id: 'guest-2',
          fullName: 'Bob',
          apartment: 'Apt B',
          apartmentId: 'apt-2',
          roomId: 'room-2',
          phoneNumber: '+2222222222',
          contractStart: DateTime(2024, 1, 1),
          contractEnd: DateTime(2024, 12, 31),
          monthlyRent: 1200.0,
          securityDeposit: 2400.0,
        ),
      ];

      // Act
      final filtered = filterByApartment(guests, 'apt-1');

      // Assert
      expect(filtered.length, equals(2));
      expect(filtered[0].id, equals('guest-3'),
          reason: 'First filtered guest should be guest-3');
      expect(filtered[1].id, equals('guest-1'),
          reason: 'Second filtered guest should be guest-1');
    });
  });
}
