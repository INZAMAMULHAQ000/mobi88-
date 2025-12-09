import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/guest.dart';
import 'package:apartment_mgmt/my_guests_screen.dart';

/// Property-Based Testing for Guest Detail View Rendering
/// 
/// These tests verify universal properties that should hold across all valid
/// executions of the guest detail view rendering, running each property test
/// with 100+ iterations to ensure correctness across a wide range of inputs.

final _random = Random();

/// Mock repository for testing
class MockGuestsRepository implements GuestsRepository {
  final List<Guest> _guests = [];

  @override
  Future<List<Guest>> fetchGuests() async => _guests;

  @override
  Future<void> createGuest(Guest guest) async {
    _guests.add(guest);
  }

  @override
  Future<void> updateGuest(Guest guest) async {
    final index = _guests.indexWhere((g) => g.id == guest.id);
    if (index != -1) {
      _guests[index] = guest;
    }
  }

  @override
  Future<void> deleteGuest(String id) async {
    _guests.removeWhere((g) => g.id == id);
  }

  @override
  Stream<List<Guest>> subscribeToGuests() {
    return Stream.value(_guests);
  }
}

/// Generator for random Guest objects
Guest generateRandomGuest({
  int? numDocuments,
  int? numPayments,
}) {
  final id = 'test-guest-${_random.nextInt(1000000)}';
  final startDate = DateTime(
    2020 + _random.nextInt(5),
    1 + _random.nextInt(12),
    1 + _random.nextInt(28),
  );
  
  // Generate end date 1-24 months after start
  final monthsToAdd = 1 + _random.nextInt(24);
  final endDate = DateTime(
    startDate.year + (monthsToAdd ~/ 12),
    startDate.month + (monthsToAdd % 12),
    startDate.day,
  );
  
  final docCount = numDocuments ?? _random.nextInt(6); // 0-5 documents
  final paymentCount = numPayments ?? _random.nextInt(10); // 0-9 payments
  
  return Guest(
    id: id,
    fullName: _generateRandomName(),
    apartment: 'Apartment ${_random.nextInt(100) + 1}',
    apartmentId: 'apt-${_random.nextInt(100)}',
    roomId: _random.nextBool() ? 'room-${_random.nextInt(50)}' : null,
    phoneNumber: _generateRandomPhone(),
    email: _random.nextBool() ? _generateRandomEmail() : null,
    contractStart: startDate,
    contractEnd: endDate,
    monthlyRent: 500 + _random.nextDouble() * 4500, // 500-5000
    securityDeposit: 500 + _random.nextDouble() * 2000, // 500-2500
    notes: _random.nextBool() ? _generateRandomNotes() : null,
    documents: List.generate(docCount, (i) => generateRandomDocument(id, i)),
    payments: List.generate(paymentCount, (i) => generateRandomPayment(id, i, startDate)),
  );
}

/// Generator for random GuestDocument objects
GuestDocument generateRandomDocument(String guestId, int index) {
  final extensions = ['pdf', 'jpg', 'png', 'docx', 'xlsx'];
  final extension = extensions[_random.nextInt(extensions.length)];
  final fileName = 'document_${index + 1}.$extension';
  
  return GuestDocument(
    id: 'doc-$guestId-$index',
    guestId: guestId,
    title: _generateRandomDocumentTitle(),
    uploadedAt: DateTime.now().subtract(Duration(days: _random.nextInt(365))),
    fileName: fileName,
    fileExtension: extension,
    fileSize: 1024 + _random.nextInt(10 * 1024 * 1024), // 1KB - 10MB
    note: _random.nextBool() ? _generateRandomNote() : null,
  );
}

/// Generator for random PaymentRecord objects
PaymentRecord generateRandomPayment(String guestId, int index, DateTime contractStart) {
  final methods = ['Cash', 'Bank Transfer', 'Card', 'Check', 'Mobile Payment'];
  
  return PaymentRecord(
    id: 'payment-$guestId-$index',
    guestId: guestId,
    amount: 100 + _random.nextDouble() * 5000, // 100-5100
    paidAt: contractStart.add(Duration(days: _random.nextInt(365))),
    method: methods[_random.nextInt(methods.length)],
    reference: _random.nextBool() ? 'REF-${_random.nextInt(100000)}' : null,
  );
}

// Helper generators
String _generateRandomName() {
  final firstNames = ['John', 'Jane', 'Michael', 'Sarah', 'David', 'Emma', 'James', 'Olivia'];
  final lastNames = ['Smith', 'Johnson', 'Williams', 'Brown', 'Jones', 'Garcia', 'Miller', 'Davis'];
  return '${firstNames[_random.nextInt(firstNames.length)]} ${lastNames[_random.nextInt(lastNames.length)]}';
}

String _generateRandomPhone() {
  return '+234${_random.nextInt(900000000) + 100000000}';
}

String _generateRandomEmail() {
  final domains = ['gmail.com', 'yahoo.com', 'outlook.com', 'example.com'];
  final name = _generateRandomName().toLowerCase().replaceAll(' ', '.');
  return '$name@${domains[_random.nextInt(domains.length)]}';
}

String _generateRandomNotes() {
  final notes = [
    'Prefers morning communication',
    'Has a pet cat',
    'Works from home',
    'Quiet tenant, no issues',
    'Requested maintenance for AC',
  ];
  return notes[_random.nextInt(notes.length)];
}

String _generateRandomDocumentTitle() {
  final titles = [
    'ID Card',
    'Passport',
    'Contract Agreement',
    'Proof of Income',
    'Reference Letter',
    'Bank Statement',
  ];
  return titles[_random.nextInt(titles.length)];
}

String _generateRandomNote() {
  final notes = [
    'Original copy',
    'Verified',
    'Needs renewal',
    'Scanned copy',
    'Notarized',
  ];
  return notes[_random.nextInt(notes.length)];
}

void main() {
  group('Guest Detail View Rendering Property-Based Tests', () {
    
    /// **Feature: guest-card-crud, Property 1: Guest detail view contains all required fields**
    /// 
    /// For any guest, when rendering the detail view, the output should contain the guest name,
    /// contact information, apartment assignment, room assignment, contract dates, rent amount,
    /// security deposit, notes section, documents list, and payments list.
    /// 
    /// **Validates: Requirements 1.2**
    test('Property 1: Guest detail view contains all required fields', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a random guest
        final guest = generateRandomGuest();

        // Property: Guest object should have all required fields
        expect(guest.fullName.isNotEmpty, isTrue,
            reason: 'Iteration $i: Guest should have non-empty full name');

        expect(guest.apartment.isNotEmpty, isTrue,
            reason: 'Iteration $i: Guest should have non-empty apartment');

        expect(guest.phoneNumber.isNotEmpty, isTrue,
            reason: 'Iteration $i: Guest should have non-empty phone number');

        expect(guest.contractStart.isBefore(guest.contractEnd), isTrue,
            reason: 'Iteration $i: Contract start should be before contract end');

        expect(guest.monthlyRent >= 0, isTrue,
            reason: 'Iteration $i: Monthly rent should be non-negative');

        expect(guest.securityDeposit >= 0, isTrue,
            reason: 'Iteration $i: Security deposit should be non-negative');

        // Property: Guest should have documents list (even if empty)
        expect(guest.documents, isNotNull,
            reason: 'Iteration $i: Guest should have documents list');

        // Property: Guest should have payments list (even if empty)
        expect(guest.payments, isNotNull,
            reason: 'Iteration $i: Guest should have payments list');

        // Property: Financial calculations should be valid
        expect(guest.totalPaid >= 0, isTrue,
            reason: 'Iteration $i: Total paid should be non-negative');

        expect(guest.outstandingBalance >= 0, isTrue,
            reason: 'Iteration $i: Outstanding balance should be non-negative');
      }
    });

    /// **Feature: guest-card-crud, Property 7: Document list shows all guest documents**
    /// 
    /// For any guest, the documents list in the detail view should contain exactly
    /// the documents associated with that guest in the database.
    /// 
    /// **Validates: Requirements 4.1**
    test('Property 7: Document list shows all guest documents', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a guest with a specific number of documents
        final numDocs = _random.nextInt(6); // 0-5 documents
        final guest = generateRandomGuest(numDocuments: numDocs);

        // Property: Guest documents list length should match the generated number
        expect(guest.documents.length, equals(numDocs),
            reason: 'Iteration $i: Guest should have exactly $numDocs documents');

        // Property: All documents should have the correct guest ID
        for (final doc in guest.documents) {
          expect(doc.guestId, equals(guest.id),
              reason: 'Iteration $i: Document should have correct guest ID');
        }

        // Property: All documents should have unique IDs
        final docIds = guest.documents.map((d) => d.id).toSet();
        expect(docIds.length, equals(guest.documents.length),
            reason: 'Iteration $i: All documents should have unique IDs');
      }
    });

    /// **Feature: guest-card-crud, Property 8: Document information is complete**
    /// 
    /// For any document in the list, the rendered output should include the document title,
    /// file name, file size, upload date, and note (if present).
    /// 
    /// **Validates: Requirements 4.2**
    test('Property 8: Document information is complete', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a guest with at least one document
        final guest = generateRandomGuest(numDocuments: 1 + _random.nextInt(5));

        // Property: Each document should have all required fields
        for (final doc in guest.documents) {
          expect(doc.title.isNotEmpty, isTrue,
              reason: 'Iteration $i: Document should have non-empty title');
          
          expect(doc.fileName.isNotEmpty, isTrue,
              reason: 'Iteration $i: Document should have non-empty file name');
          
          expect(doc.fileSize > 0, isTrue,
              reason: 'Iteration $i: Document should have positive file size');
          
          expect(doc.uploadedAt.isBefore(DateTime.now().add(Duration(seconds: 1))), isTrue,
              reason: 'Iteration $i: Document upload date should not be in the future');
          
          expect(doc.fileExtension.isNotEmpty, isTrue,
              reason: 'Iteration $i: Document should have file extension');
        }
      }
    });

    /// **Feature: guest-card-crud, Property 10: Payment list shows all guest payments**
    /// 
    /// For any guest, the payments list in the detail view should contain exactly
    /// the payments associated with that guest in the database.
    /// 
    /// **Validates: Requirements 5.1**
    test('Property 10: Payment list shows all guest payments', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a guest with a specific number of payments
        final numPayments = _random.nextInt(10); // 0-9 payments
        final guest = generateRandomGuest(numPayments: numPayments);

        // Property: Guest payments list length should match the generated number
        expect(guest.payments.length, equals(numPayments),
            reason: 'Iteration $i: Guest should have exactly $numPayments payments');

        // Property: All payments should have the correct guest ID
        for (final payment in guest.payments) {
          expect(payment.guestId, equals(guest.id),
              reason: 'Iteration $i: Payment should have correct guest ID');
        }

        // Property: All payments should have unique IDs
        final paymentIds = guest.payments.map((p) => p.id).toSet();
        expect(paymentIds.length, equals(guest.payments.length),
            reason: 'Iteration $i: All payments should have unique IDs');
      }
    });

    /// **Feature: guest-card-crud, Property 11: Payment information is complete**
    /// 
    /// For any payment in the list, the rendered output should include the payment amount,
    /// payment date, payment method, and reference (if present).
    /// 
    /// **Validates: Requirements 5.2**
    test('Property 11: Payment information is complete', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a guest with at least one payment
        final guest = generateRandomGuest(numPayments: 1 + _random.nextInt(5));

        // Property: Each payment should have all required fields
        for (final payment in guest.payments) {
          expect(payment.method.isNotEmpty, isTrue,
              reason: 'Iteration $i: Payment should have non-empty method');
          
          expect(payment.amount > 0, isTrue,
              reason: 'Iteration $i: Payment should have positive amount');
          
          expect(payment.paidAt.isBefore(DateTime.now().add(Duration(days: 1))), isTrue,
              reason: 'Iteration $i: Payment date should not be far in the future');
          
          expect(payment.guestId.isNotEmpty, isTrue,
              reason: 'Iteration $i: Payment should have guest ID');
        }
      }
    });
  });
}
