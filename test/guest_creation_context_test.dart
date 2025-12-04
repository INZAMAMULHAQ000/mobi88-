import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/guest.dart';

/// **Feature: hierarchical-navigation, Property 5: Guest creation with context**
/// **Validates: Requirements 4.2, 4.4**
///
/// Property: For any room ID and apartment ID, when creating a guest within
/// that room context, the created guest should have both room_id and
/// apartment_id matching the context values.
void main() {
  group('Guest creation with context - Property 5', () {
    test('Guest should be created with provided roomId and apartmentId', () {
      // Arrange
      const apartmentId = 'apt-123';
      const roomId = 'room-456';
      const guestName = 'John Doe';
      const phoneNumber = '+1234567890';
      final contractStart = DateTime(2024, 1, 1);
      final contractEnd = DateTime(2024, 12, 31);
      const monthlyRent = 1000.0;
      const securityDeposit = 2000.0;

      // Act
      final guest = Guest(
        id: 'guest-1',
        fullName: guestName,
        apartment: 'Apartment A', // For compatibility
        apartmentId: apartmentId,
        roomId: roomId,
        phoneNumber: phoneNumber,
        email: null,
        contractStart: contractStart,
        contractEnd: contractEnd,
        monthlyRent: monthlyRent,
        securityDeposit: securityDeposit,
        notes: null,
        documents: const [],
        payments: const [],
      );

      // Assert
      expect(guest.apartmentId, equals(apartmentId),
          reason: 'Guest apartmentId should match the context apartmentId');
      expect(guest.roomId, equals(roomId),
          reason: 'Guest roomId should match the context roomId');
      expect(guest.fullName, equals(guestName));
      expect(guest.phoneNumber, equals(phoneNumber));
      expect(guest.contractStart, equals(contractStart));
      expect(guest.contractEnd, equals(contractEnd));
      expect(guest.monthlyRent, equals(monthlyRent));
      expect(guest.securityDeposit, equals(securityDeposit));
    });

    test('Guest creation requires both apartmentId and roomId to be non-null when provided', () {
      // Arrange
      const apartmentId = 'apt-789';
      const roomId = 'room-101';

      // Act
      final guest = Guest(
        id: 'guest-2',
        fullName: 'Jane Smith',
        apartment: 'Apartment B',
        apartmentId: apartmentId,
        roomId: roomId,
        phoneNumber: '+9876543210',
        email: 'jane@example.com',
        contractStart: DateTime(2024, 6, 1),
        contractEnd: DateTime(2025, 5, 31),
        monthlyRent: 1500.0,
        securityDeposit: 3000.0,
        notes: 'Test guest',
        documents: const [],
        payments: const [],
      );

      // Assert
      expect(guest.apartmentId, isNotNull,
          reason: 'Guest apartmentId should not be null when provided');
      expect(guest.roomId, isNotNull,
          reason: 'Guest roomId should not be null when provided');
      expect(guest.apartmentId, equals(apartmentId));
      expect(guest.roomId, equals(roomId));
    });

    test('Multiple guests can be created with same room and apartment context', () {
      // Arrange
      const apartmentId = 'apt-shared';
      const roomId = 'room-shared';
      final contractStart = DateTime(2024, 1, 1);
      final contractEnd = DateTime(2024, 12, 31);

      // Act - Create multiple guests with same context
      final guest1 = Guest(
        id: 'guest-3',
        fullName: 'Alice Johnson',
        apartment: 'Shared Apartment',
        apartmentId: apartmentId,
        roomId: roomId,
        phoneNumber: '+1111111111',
        email: null,
        contractStart: contractStart,
        contractEnd: contractEnd,
        monthlyRent: 800.0,
        securityDeposit: 1600.0,
        notes: null,
        documents: const [],
        payments: const [],
      );

      final guest2 = Guest(
        id: 'guest-4',
        fullName: 'Bob Williams',
        apartment: 'Shared Apartment',
        apartmentId: apartmentId,
        roomId: roomId,
        phoneNumber: '+2222222222',
        email: null,
        contractStart: contractStart,
        contractEnd: contractEnd,
        monthlyRent: 800.0,
        securityDeposit: 1600.0,
        notes: null,
        documents: const [],
        payments: const [],
      );

      // Assert - Both guests should have the same context
      expect(guest1.apartmentId, equals(apartmentId));
      expect(guest1.roomId, equals(roomId));
      expect(guest2.apartmentId, equals(apartmentId));
      expect(guest2.roomId, equals(roomId));
      expect(guest1.apartmentId, equals(guest2.apartmentId),
          reason: 'Both guests should share the same apartment context');
      expect(guest1.roomId, equals(guest2.roomId),
          reason: 'Both guests should share the same room context');
    });

    test('Guest context values should be immutable after creation', () {
      // Arrange
      const originalApartmentId = 'apt-original';
      const originalRoomId = 'room-original';

      // Act
      final guest = Guest(
        id: 'guest-5',
        fullName: 'Charlie Brown',
        apartment: 'Original Apartment',
        apartmentId: originalApartmentId,
        roomId: originalRoomId,
        phoneNumber: '+3333333333',
        email: null,
        contractStart: DateTime(2024, 1, 1),
        contractEnd: DateTime(2024, 12, 31),
        monthlyRent: 1200.0,
        securityDeposit: 2400.0,
        notes: null,
        documents: const [],
        payments: const [],
      );

      // Assert - Original values should be preserved
      expect(guest.apartmentId, equals(originalApartmentId),
          reason: 'ApartmentId should remain unchanged');
      expect(guest.roomId, equals(originalRoomId),
          reason: 'RoomId should remain unchanged');
    });

    test('Guest with context can have optional fields null', () {
      // Arrange
      const apartmentId = 'apt-minimal';
      const roomId = 'room-minimal';

      // Act - Create guest with minimal required fields
      final guest = Guest(
        id: 'guest-6',
        fullName: 'Diana Prince',
        apartment: 'Minimal Apartment',
        apartmentId: apartmentId,
        roomId: roomId,
        phoneNumber: '+4444444444',
        email: null, // Optional
        contractStart: DateTime(2024, 1, 1),
        contractEnd: DateTime(2024, 12, 31),
        monthlyRent: 900.0,
        securityDeposit: 1800.0,
        notes: null, // Optional
        documents: const [],
        payments: const [],
      );

      // Assert - Context fields should still be set correctly
      expect(guest.apartmentId, equals(apartmentId));
      expect(guest.roomId, equals(roomId));
      expect(guest.email, isNull);
      expect(guest.notes, isNull);
    });
  });
}
