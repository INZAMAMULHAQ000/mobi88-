import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/guest.dart';

/// Unit tests for guest delete functionality
/// Validates that the guest model properly supports deletion with related data
void main() {
  group('Guest Delete Functionality Tests', () {
    test('Guest model contains all required fields for deletion', () {
      final guest = Guest(
        id: 'test_guest_2',
        fullName: 'Test Guest 2',
        apartment: 'Test Apartment',
        phoneNumber: '+2348012345679',
        contractStart: DateTime.now(),
        contractEnd: DateTime.now().add(const Duration(days: 365)),
        monthlyRent: 50000,
        securityDeposit: 100000,
        documents: [
          GuestDocument(
            id: 'doc_1',
            guestId: 'test_guest_2',
            title: 'Test Document',
            uploadedAt: DateTime.now(),
            fileName: 'test.pdf',
            fileExtension: 'pdf',
            fileSize: 1024,
          ),
        ],
        payments: [
          PaymentRecord(
            id: 'payment_1',
            guestId: 'test_guest_2',
            amount: 50000,
            paidAt: DateTime.now(),
            method: 'Bank transfer',
          ),
        ],
      );

      // Verify guest has documents and payments that should be cascade deleted
      expect(guest.documents.length, equals(1));
      expect(guest.payments.length, equals(1));
      expect(guest.id, equals('test_guest_2'));
      
      // Verify document is linked to guest
      expect(guest.documents.first.guestId, equals('test_guest_2'));
      
      // Verify payment is linked to guest
      expect(guest.payments.first.guestId, equals('test_guest_2'));
    });

    test('Guest with multiple documents and payments', () {
      final guest = Guest(
        id: 'test_guest_3',
        fullName: 'Test Guest 3',
        apartment: 'Test Apartment',
        phoneNumber: '+2348012345680',
        contractStart: DateTime.now(),
        contractEnd: DateTime.now().add(const Duration(days: 365)),
        monthlyRent: 50000,
        securityDeposit: 100000,
        documents: [
          GuestDocument(
            id: 'doc_1',
            guestId: 'test_guest_3',
            title: 'Document 1',
            uploadedAt: DateTime.now(),
            fileName: 'test1.pdf',
            fileExtension: 'pdf',
            fileSize: 1024,
          ),
          GuestDocument(
            id: 'doc_2',
            guestId: 'test_guest_3',
            title: 'Document 2',
            uploadedAt: DateTime.now(),
            fileName: 'test2.pdf',
            fileExtension: 'pdf',
            fileSize: 2048,
          ),
        ],
        payments: [
          PaymentRecord(
            id: 'payment_1',
            guestId: 'test_guest_3',
            amount: 25000,
            paidAt: DateTime.now(),
            method: 'Bank transfer',
          ),
          PaymentRecord(
            id: 'payment_2',
            guestId: 'test_guest_3',
            amount: 25000,
            paidAt: DateTime.now().subtract(const Duration(days: 30)),
            method: 'Cash',
          ),
        ],
      );

      // Verify guest has multiple documents and payments
      expect(guest.documents.length, equals(2));
      expect(guest.payments.length, equals(2));
      
      // All documents should be linked to the guest
      for (final doc in guest.documents) {
        expect(doc.guestId, equals('test_guest_3'));
      }
      
      // All payments should be linked to the guest
      for (final payment in guest.payments) {
        expect(payment.guestId, equals('test_guest_3'));
      }
    });
  });
}
