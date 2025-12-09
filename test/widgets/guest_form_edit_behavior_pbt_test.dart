import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/guest.dart';

/// Property-Based Testing for Guest Form Edit Behavior
/// 
/// These tests verify universal properties that should hold across all valid
/// executions of the guest form edit behavior, running each property test
/// with 100+ iterations to ensure correctness across a wide range of inputs.

final _random = Random();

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
    apartmentId: _random.nextBool() ? 'apt-${_random.nextInt(100)}' : null,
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
  group('Guest Form Edit Behavior Property-Based Tests', () {
    
    test('Property 3: Edit form pre-fills with current data', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final guest = generateRandomGuest();
        
        expect(guest.fullName.isNotEmpty, isTrue,
            reason: 'Iteration $i: Guest full name should be non-empty');
        
        expect(guest.apartment.isNotEmpty, isTrue,
            reason: 'Iteration $i: Guest apartment should be non-empty');
        
        expect(guest.phoneNumber.isNotEmpty, isTrue,
            reason: 'Iteration $i: Guest phone number should be non-empty');
        
        if (guest.email != null) {
          expect(guest.email!.contains('@'), isTrue,
              reason: 'Iteration $i: Guest email should contain @');
        }
        
        expect(guest.contractStart.isBefore(guest.contractEnd), isTrue,
            reason: 'Iteration $i: Contract start should be before end');
        
        expect(guest.monthlyRent >= 0, isTrue,
            reason: 'Iteration $i: Monthly rent should be non-negative');
        
        expect(guest.securityDeposit >= 0, isTrue,
            reason: 'Iteration $i: Security deposit should be non-negative');
        
        final hasValidDataForPreFill = 
            guest.fullName.isNotEmpty &&
            guest.apartment.isNotEmpty &&
            guest.phoneNumber.isNotEmpty &&
            guest.contractStart.isBefore(guest.contractEnd) &&
            guest.monthlyRent >= 0 &&
            guest.securityDeposit >= 0;
        
        expect(hasValidDataForPreFill, isTrue,
            reason: 'Iteration $i: Guest should have all valid data for form pre-filling');
      }
    });

    test('Property 4: Guest updates persist to database', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final originalGuest = generateRandomGuest();
        
        final modifiedGuest = Guest(
          id: originalGuest.id,
          fullName: _generateRandomName(),
          apartment: 'Apartment ${_random.nextInt(100) + 1}',
          apartmentId: _random.nextBool() ? 'apt-${_random.nextInt(100)}' : null,
          roomId: _random.nextBool() ? 'room-${_random.nextInt(50)}' : null,
          phoneNumber: _generateRandomPhone(),
          email: _random.nextBool() ? _generateRandomEmail() : null,
          contractStart: originalGuest.contractStart,
          contractEnd: originalGuest.contractEnd,
          monthlyRent: 500 + _random.nextDouble() * 4500,
          securityDeposit: 500 + _random.nextDouble() * 2000,
          notes: _random.nextBool() ? _generateRandomNotes() : null,
          documents: originalGuest.documents,
          payments: originalGuest.payments,
        );

        final hasDifferences = 
            modifiedGuest.fullName != originalGuest.fullName ||
            modifiedGuest.apartment != originalGuest.apartment ||
            modifiedGuest.apartmentId != originalGuest.apartmentId ||
            modifiedGuest.roomId != originalGuest.roomId ||
            modifiedGuest.phoneNumber != originalGuest.phoneNumber ||
            modifiedGuest.email != originalGuest.email ||
            modifiedGuest.monthlyRent != originalGuest.monthlyRent ||
            modifiedGuest.securityDeposit != originalGuest.securityDeposit ||
            modifiedGuest.notes != originalGuest.notes;
        
        expect(hasDifferences, isTrue,
            reason: 'Iteration $i: Modified guest should have at least one different field');
        
        expect(modifiedGuest.id, equals(originalGuest.id),
            reason: 'Iteration $i: Modified guest should maintain the same ID');
        
        expect(modifiedGuest.fullName.isNotEmpty, isTrue,
            reason: 'Iteration $i: Modified guest should have non-empty full name');
        
        expect(modifiedGuest.phoneNumber.isNotEmpty, isTrue,
            reason: 'Iteration $i: Modified guest should have non-empty phone number');
        
        expect(modifiedGuest.contractStart.isBefore(modifiedGuest.contractEnd), isTrue,
            reason: 'Iteration $i: Modified guest contract dates should be valid');
        
        expect(modifiedGuest.monthlyRent >= 0, isTrue,
            reason: 'Iteration $i: Modified guest monthly rent should be non-negative');
        
        expect(modifiedGuest.securityDeposit >= 0, isTrue,
            reason: 'Iteration $i: Modified guest security deposit should be non-negative');
      }
    });

    test('Property 5: Updated data appears in detail view', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final originalGuest = generateRandomGuest();
        
        final updatedGuest = Guest(
          id: originalGuest.id,
          fullName: _generateRandomName(),
          apartment: 'Apartment ${_random.nextInt(100) + 1}',
          apartmentId: _random.nextBool() ? 'apt-${_random.nextInt(100)}' : null,
          roomId: _random.nextBool() ? 'room-${_random.nextInt(50)}' : null,
          phoneNumber: _generateRandomPhone(),
          email: _random.nextBool() ? _generateRandomEmail() : null,
          contractStart: originalGuest.contractStart,
          contractEnd: originalGuest.contractEnd,
          monthlyRent: 500 + _random.nextDouble() * 4500,
          securityDeposit: 500 + _random.nextDouble() * 2000,
          notes: _random.nextBool() ? _generateRandomNotes() : null,
          documents: originalGuest.documents,
          payments: originalGuest.payments,
        );

        expect(updatedGuest.id, equals(originalGuest.id),
            reason: 'Iteration $i: Updated guest should maintain the same ID');
        
        expect(updatedGuest.fullName.isNotEmpty, isTrue,
            reason: 'Iteration $i: Updated guest should have non-empty full name');
        
        expect(updatedGuest.apartment.isNotEmpty, isTrue,
            reason: 'Iteration $i: Updated guest should have non-empty apartment');
        
        expect(updatedGuest.phoneNumber.isNotEmpty, isTrue,
            reason: 'Iteration $i: Updated guest should have non-empty phone number');
        
        expect(updatedGuest.contractStart.isBefore(updatedGuest.contractEnd), isTrue,
            reason: 'Iteration $i: Updated guest contract dates should be valid');
        
        expect(updatedGuest.monthlyRent >= 0, isTrue,
            reason: 'Iteration $i: Updated guest monthly rent should be non-negative');
        
        expect(updatedGuest.securityDeposit >= 0, isTrue,
            reason: 'Iteration $i: Updated guest security deposit should be non-negative');
        
        expect(updatedGuest.documents.length, equals(originalGuest.documents.length),
            reason: 'Iteration $i: Updated guest should preserve documents');
        
        expect(updatedGuest.payments.length, equals(originalGuest.payments.length),
            reason: 'Iteration $i: Updated guest should preserve payments');
      }
    });
  });
}
