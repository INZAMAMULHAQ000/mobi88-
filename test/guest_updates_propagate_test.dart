import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/guest.dart';

/// **Feature: hierarchical-navigation, Property 6: Guest updates propagate across views**
/// **Validates: Requirements 5.5**
///
/// Property: For any guest update operation, all views displaying that guest
/// should reflect the updated information.
///
/// Note: This test validates the immutability and update semantics of the Guest model.
/// The actual propagation across views is handled by the controller's notifyListeners()
/// mechanism, which is tested through integration tests.
void main() {
  group('Guest updates propagate - Property 6', () {
    test('Guest copyWith should create a new instance with updated values', () {
      // Arrange
      final originalGuest = Guest(
        id: 'guest-1',
        fullName: 'John Doe',
        apartment: 'Apartment A',
        apartmentId: 'apt-123',
        roomId: 'room-456',
        phoneNumber: '+1234567890',
        email: 'john@example.com',
        contractStart: DateTime(2024, 1, 1),
        contractEnd: DateTime(2024, 12, 31),
        monthlyRent: 1000.0,
        securityDeposit: 2000.0,
        notes: 'Original notes',
        documents: const [],
        payments: const [],
      );

      // Act - Update guest information
      final updatedGuest = originalGuest.copyWith(
        fullName: 'John Smith',
        phoneNumber: '+9876543210',
        email: 'johnsmith@example.com',
        monthlyRent: 1200.0,
        notes: 'Updated notes',
      );

      // Assert - Updated guest should have new values
      expect(updatedGuest.id, equals(originalGuest.id),
          reason: 'Guest ID should remain the same');
      expect(updatedGuest.fullName, equals('John Smith'),
          reason: 'Full name should be updated');
      expect(updatedGuest.phoneNumber, equals('+9876543210'),
          reason: 'Phone number should be updated');
      expect(updatedGuest.email, equals('johnsmith@example.com'),
          reason: 'Email should be updated');
      expect(updatedGuest.monthlyRent, equals(1200.0),
          reason: 'Monthly rent should be updated');
      expect(updatedGuest.notes, equals('Updated notes'),
          reason: 'Notes should be updated');

      // Assert - Unchanged fields should remain the same
      expect(updatedGuest.apartmentId, equals(originalGuest.apartmentId),
          reason: 'ApartmentId should remain unchanged');
      expect(updatedGuest.roomId, equals(originalGuest.roomId),
          reason: 'RoomId should remain unchanged');
      expect(updatedGuest.contractStart, equals(originalGuest.contractStart),
          reason: 'Contract start should remain unchanged');
      expect(updatedGuest.contractEnd, equals(originalGuest.contractEnd),
          reason: 'Contract end should remain unchanged');
      expect(updatedGuest.securityDeposit, equals(originalGuest.securityDeposit),
          reason: 'Security deposit should remain unchanged');
    });

    test('Guest update should preserve identity through ID', () {
      // Arrange
      const guestId = 'guest-unique-123';
      final guest = Guest(
        id: guestId,
        fullName: 'Alice Johnson',
        apartment: 'Apartment B',
        apartmentId: 'apt-789',
        roomId: 'room-101',
        phoneNumber: '+1111111111',
        email: null,
        contractStart: DateTime(2024, 1, 1),
        contractEnd: DateTime(2024, 12, 31),
        monthlyRent: 800.0,
        securityDeposit: 1600.0,
        notes: null,
        documents: const [],
        payments: const [],
      );

      // Act - Perform multiple updates
      final update1 = guest.copyWith(fullName: 'Alice Smith');
      final update2 = update1.copyWith(phoneNumber: '+2222222222');
      final update3 = update2.copyWith(email: 'alice@example.com');

      // Assert - All versions should have the same ID
      expect(guest.id, equals(guestId));
      expect(update1.id, equals(guestId));
      expect(update2.id, equals(guestId));
      expect(update3.id, equals(guestId));

      // Assert - Final update should have all changes
      expect(update3.fullName, equals('Alice Smith'));
      expect(update3.phoneNumber, equals('+2222222222'));
      expect(update3.email, equals('alice@example.com'));
    });

    test('Guest equality should be based on ID', () {
      // Arrange
      const guestId = 'guest-equality-test';
      final guest1 = Guest(
        id: guestId,
        fullName: 'Bob Williams',
        apartment: 'Apartment C',
        apartmentId: 'apt-456',
        roomId: 'room-202',
        phoneNumber: '+3333333333',
        email: null,
        contractStart: DateTime(2024, 1, 1),
        contractEnd: DateTime(2024, 12, 31),
        monthlyRent: 900.0,
        securityDeposit: 1800.0,
        notes: null,
        documents: const [],
        payments: const [],
      );

      final guest2 = Guest(
        id: guestId,
        fullName: 'Robert Williams', // Different name
        apartment: 'Apartment C',
        apartmentId: 'apt-456',
        roomId: 'room-202',
        phoneNumber: '+4444444444', // Different phone
        email: 'bob@example.com', // Different email
        contractStart: DateTime(2024, 1, 1),
        contractEnd: DateTime(2024, 12, 31),
        monthlyRent: 1000.0, // Different rent
        securityDeposit: 2000.0, // Different deposit
        notes: 'Different notes',
        documents: const [],
        payments: const [],
      );

      // Assert - Guests with same ID should be equal
      expect(guest1, equals(guest2),
          reason: 'Guests with the same ID should be considered equal');
      expect(guest1.hashCode, equals(guest2.hashCode),
          reason: 'Guests with the same ID should have the same hash code');
    });

    test('Guest update should allow changing room and apartment assignments', () {
      // Arrange
      final guest = Guest(
        id: 'guest-reassign',
        fullName: 'Charlie Brown',
        apartment: 'Apartment D',
        apartmentId: 'apt-old',
        roomId: 'room-old',
        phoneNumber: '+5555555555',
        email: null,
        contractStart: DateTime(2024, 1, 1),
        contractEnd: DateTime(2024, 12, 31),
        monthlyRent: 1100.0,
        securityDeposit: 2200.0,
        notes: null,
        documents: const [],
        payments: const [],
      );

      // Act - Reassign to new apartment and room
      final reassignedGuest = guest.copyWith(
        apartment: 'Apartment E',
        apartmentId: 'apt-new',
        roomId: 'room-new',
      );

      // Assert - Guest should have new apartment and room assignments
      expect(reassignedGuest.id, equals(guest.id),
          reason: 'Guest ID should remain the same');
      expect(reassignedGuest.apartment, equals('Apartment E'),
          reason: 'Apartment name should be updated');
      expect(reassignedGuest.apartmentId, equals('apt-new'),
          reason: 'ApartmentId should be updated');
      expect(reassignedGuest.roomId, equals('room-new'),
          reason: 'RoomId should be updated');

      // Assert - Other fields should remain unchanged
      expect(reassignedGuest.fullName, equals(guest.fullName));
      expect(reassignedGuest.phoneNumber, equals(guest.phoneNumber));
      expect(reassignedGuest.monthlyRent, equals(guest.monthlyRent));
    });

    test('Guest update should handle documents and payments collections', () {
      // Arrange
      final document1 = GuestDocument(
        id: 'doc-1',
        guestId: 'guest-docs',
        title: 'ID Card',
        uploadedAt: DateTime(2024, 1, 1),
        fileName: 'id.pdf',
        fileExtension: 'pdf',
        fileSize: 1024,
        note: null,
      );

      final payment1 = PaymentRecord(
        id: 'pay-1',
        guestId: 'guest-docs',
        amount: 1000.0,
        paidAt: DateTime(2024, 1, 15),
        method: 'Bank Transfer',
        reference: 'REF001',
      );

      final guest = Guest(
        id: 'guest-docs',
        fullName: 'Diana Prince',
        apartment: 'Apartment F',
        apartmentId: 'apt-docs',
        roomId: 'room-docs',
        phoneNumber: '+6666666666',
        email: null,
        contractStart: DateTime(2024, 1, 1),
        contractEnd: DateTime(2024, 12, 31),
        monthlyRent: 1300.0,
        securityDeposit: 2600.0,
        notes: null,
        documents: [document1],
        payments: [payment1],
      );

      // Act - Update guest with new documents and payments
      final document2 = GuestDocument(
        id: 'doc-2',
        guestId: 'guest-docs',
        title: 'Contract',
        uploadedAt: DateTime(2024, 1, 2),
        fileName: 'contract.pdf',
        fileExtension: 'pdf',
        fileSize: 2048,
        note: null,
      );

      final payment2 = PaymentRecord(
        id: 'pay-2',
        guestId: 'guest-docs',
        amount: 1300.0,
        paidAt: DateTime(2024, 2, 15),
        method: 'Cash',
        reference: null,
      );

      final updatedGuest = guest.copyWith(
        documents: [document1, document2],
        payments: [payment1, payment2],
      );

      // Assert - Updated guest should have new collections
      expect(updatedGuest.documents.length, equals(2),
          reason: 'Guest should have 2 documents');
      expect(updatedGuest.payments.length, equals(2),
          reason: 'Guest should have 2 payments');
      expect(updatedGuest.documents, contains(document1));
      expect(updatedGuest.documents, contains(document2));
      expect(updatedGuest.payments, contains(payment1));
      expect(updatedGuest.payments, contains(payment2));
    });

    test('Guest update should correctly calculate derived properties', () {
      // Arrange
      final payment1 = PaymentRecord(
        id: 'pay-1',
        guestId: 'guest-calc',
        amount: 500.0,
        paidAt: DateTime(2024, 1, 15),
        method: 'Bank Transfer',
        reference: null,
      );

      final payment2 = PaymentRecord(
        id: 'pay-2',
        guestId: 'guest-calc',
        amount: 500.0,
        paidAt: DateTime(2024, 2, 15),
        method: 'Cash',
        reference: null,
      );

      final guest = Guest(
        id: 'guest-calc',
        fullName: 'Eve Adams',
        apartment: 'Apartment G',
        apartmentId: 'apt-calc',
        roomId: 'room-calc',
        phoneNumber: '+7777777777',
        email: null,
        contractStart: DateTime(2024, 1, 1),
        contractEnd: DateTime(2024, 12, 31),
        monthlyRent: 1000.0,
        securityDeposit: 2000.0,
        notes: null,
        documents: const [],
        payments: [payment1],
      );

      // Act - Add another payment
      final updatedGuest = guest.copyWith(
        payments: [payment1, payment2],
      );

      // Assert - Derived properties should be calculated correctly
      expect(guest.totalPaid, equals(500.0),
          reason: 'Original guest should have 500.0 paid');
      expect(updatedGuest.totalPaid, equals(1000.0),
          reason: 'Updated guest should have 1000.0 paid');

      // Outstanding balance should reflect the new payment
      final originalOutstanding = guest.outstandingBalance;
      final updatedOutstanding = updatedGuest.outstandingBalance;
      expect(updatedOutstanding, lessThan(originalOutstanding),
          reason: 'Outstanding balance should decrease after payment');
    });

    test('Guest toString should include ID and context information', () {
      // Arrange
      final guest = Guest(
        id: 'guest-string',
        fullName: 'Frank Miller',
        apartment: 'Apartment H',
        apartmentId: 'apt-string',
        roomId: 'room-string',
        phoneNumber: '+8888888888',
        email: null,
        contractStart: DateTime(2024, 1, 1),
        contractEnd: DateTime(2024, 12, 31),
        monthlyRent: 1400.0,
        securityDeposit: 2800.0,
        notes: null,
        documents: const [],
        payments: const [],
      );

      // Act
      final guestString = guest.toString();

      // Assert - String representation should include key information
      expect(guestString, contains('guest-string'),
          reason: 'String should contain guest ID');
      expect(guestString, contains('Frank Miller'),
          reason: 'String should contain guest name');
      expect(guestString, contains('apt-string'),
          reason: 'String should contain apartment ID');
      expect(guestString, contains('room-string'),
          reason: 'String should contain room ID');
    });
  });
}
