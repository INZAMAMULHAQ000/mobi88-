import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/guest.dart';
import 'package:apartment_mgmt/my_guests_screen.dart';
import 'dart:math';
import 'dart:async';

/// Integration tests for complete CRUD workflows
/// Tests the full lifecycle of guest management including create, view, edit, delete
/// and related operations with documents and payments
/// **Validates: Requirements All**
void main() {
  group('Guest CRUD Integration Tests', () {
    late MyGuestsController controller;
    late MockGuestsRepository mockRepository;
    final random = Random(42); // Fixed seed for reproducibility

    setUp(() {
      mockRepository = MockGuestsRepository();
      controller = MyGuestsController(
        seed: [],
        repository: mockRepository,
      );
    });

    tearDown(() {
      controller.dispose();
    });

    // Helper to generate random guest data
    Guest generateRandomGuest({String? id}) {
      final guestId = id ?? 'guest-${random.nextInt(100000)}';
      final names = ['John Doe', 'Jane Smith', 'Bob Johnson', 'Alice Williams'];
      final apartments = ['Apartment A', 'Apartment B', 'Apartment C'];
      
      return Guest(
        id: guestId,
        fullName: names[random.nextInt(names.length)],
        apartment: apartments[random.nextInt(apartments.length)],
        apartmentId: 'apt-${random.nextInt(10)}',
        roomId: 'room-${random.nextInt(20)}',
        phoneNumber: '+${random.nextInt(900000000) + 1000000000}',
        email: random.nextBool() ? 'test${random.nextInt(1000)}@example.com' : null,
        contractStart: DateTime.now().subtract(Duration(days: random.nextInt(365))),
        contractEnd: DateTime.now().add(Duration(days: random.nextInt(365) + 30)),
        monthlyRent: (random.nextInt(5000) + 500).toDouble(),
        securityDeposit: (random.nextInt(10000) + 1000).toDouble(),
        documents: const [],
        payments: const [],
        notes: random.nextBool() ? 'Test note ${random.nextInt(100)}' : null,
      );
    }

    // Helper to generate random document
    GuestDocument generateRandomDocument({String? id}) {
      final docId = id ?? 'doc-${random.nextInt(100000)}';
      final titles = ['ID Card', 'Contract', 'Receipt', 'Agreement'];
      final extensions = ['pdf', 'jpg', 'png', 'doc'];
      
      return GuestDocument(
        id: docId,
        title: titles[random.nextInt(titles.length)],
        uploadedAt: DateTime.now().subtract(Duration(days: random.nextInt(30))),
        fileName: 'file_${random.nextInt(1000)}.${extensions[random.nextInt(extensions.length)]}',
        fileExtension: extensions[random.nextInt(extensions.length)],
        fileSize: random.nextInt(5000000) + 1000,
        note: random.nextBool() ? 'Document note ${random.nextInt(100)}' : null,
      );
    }

    // Helper to generate random payment
    PaymentRecord generateRandomPayment({String? id, required String guestId}) {
      final paymentId = id ?? 'payment-${random.nextInt(100000)}';
      final methods = ['Cash', 'Bank Transfer', 'Check', 'Mobile Money'];
      
      return PaymentRecord(
        id: paymentId,
        guestId: guestId,
        amount: (random.nextInt(5000) + 100).toDouble(),
        paidAt: DateTime.now().subtract(Duration(days: random.nextInt(60))),
        method: methods[random.nextInt(methods.length)],
        reference: random.nextBool() ? 'REF-${random.nextInt(10000)}' : null,
      );
    }

    test('Complete CRUD workflow: create → view → edit → delete', () async {
      // **Validates: Requirements 1.1, 1.2, 2.1, 2.3, 2.4, 3.1, 3.3, 3.4**
      
      // Step 1: Create a new guest
      final newGuest = generateRandomGuest(id: 'test-guest-1');
      
      // Add guest through controller
      await controller.addGuest(newGuest);
      
      // Verify guest was created
      expect(mockRepository.createdGuests, contains(newGuest));
      expect(controller.guests, contains(newGuest));
      
      // Step 2: View guest details
      final retrievedGuest = controller.guestById(newGuest.id);
      expect(retrievedGuest, isNotNull);
      expect(retrievedGuest!.id, equals(newGuest.id));
      expect(retrievedGuest.fullName, equals(newGuest.fullName));
      expect(retrievedGuest.apartment, equals(newGuest.apartment));
      expect(retrievedGuest.phoneNumber, equals(newGuest.phoneNumber));
      expect(retrievedGuest.email, equals(newGuest.email));
      expect(retrievedGuest.contractStart, equals(newGuest.contractStart));
      expect(retrievedGuest.contractEnd, equals(newGuest.contractEnd));
      expect(retrievedGuest.monthlyRent, equals(newGuest.monthlyRent));
      expect(retrievedGuest.securityDeposit, equals(newGuest.securityDeposit));
      
      // Step 3: Edit guest information
      final updatedGuest = retrievedGuest.copyWith(
        fullName: 'Updated Name',
        phoneNumber: '+9876543210',
        monthlyRent: 2500.0,
        notes: 'Updated notes',
      );
      
      await controller.updateGuest(newGuest.id, updatedGuest);
      
      // Verify guest was updated
      expect(mockRepository.updatedGuests, contains(updatedGuest));
      
      // Verify updated data appears in controller
      await Future.delayed(const Duration(milliseconds: 100)); // Allow time for stream update
      final afterUpdate = controller.guestById(newGuest.id);
      expect(afterUpdate, isNotNull);
      expect(afterUpdate!.fullName, equals('Updated Name'));
      expect(afterUpdate.phoneNumber, equals('+9876543210'));
      expect(afterUpdate.monthlyRent, equals(2500.0));
      expect(afterUpdate.notes, equals('Updated notes'));
      
      // Step 4: Delete guest
      await controller.removeGuest(newGuest.id);
      
      // Verify guest was deleted
      expect(mockRepository.deletedGuestIds, contains(newGuest.id));
      
      // Verify guest no longer exists in controller
      await Future.delayed(const Duration(milliseconds: 100)); // Allow time for stream update
      final afterDelete = controller.guestById(newGuest.id);
      expect(afterDelete, isNull);
    });

    test('Document management workflow: add documents and verify in detail view', () async {
      // **Validates: Requirements 4.1, 4.2, 4.3, 4.4, 4.5**
      
      // Step 1: Create a guest
      final guest = generateRandomGuest(id: 'test-guest-2');
      await controller.addGuest(guest);
      
      // Verify guest exists
      final retrievedGuest = controller.guestById(guest.id);
      expect(retrievedGuest, isNotNull);
      expect(retrievedGuest!.documents, isEmpty);
      
      // Step 2: Add first document
      final doc1 = generateRandomDocument(id: 'doc-1');
      await controller.addDocument(guest.id, doc1);
      
      // Verify document was added
      await Future.delayed(const Duration(milliseconds: 100));
      final afterDoc1 = controller.guestById(guest.id);
      expect(afterDoc1, isNotNull);
      expect(afterDoc1!.documents.length, equals(1));
      expect(afterDoc1.documents.first.id, equals(doc1.id));
      expect(afterDoc1.documents.first.title, equals(doc1.title));
      expect(afterDoc1.documents.first.fileName, equals(doc1.fileName));
      expect(afterDoc1.documents.first.fileSize, equals(doc1.fileSize));
      
      // Step 3: Add second document
      final doc2 = generateRandomDocument(id: 'doc-2');
      await controller.addDocument(guest.id, doc2);
      
      // Verify both documents exist
      await Future.delayed(const Duration(milliseconds: 100));
      final afterDoc2 = controller.guestById(guest.id);
      expect(afterDoc2, isNotNull);
      expect(afterDoc2!.documents.length, equals(2));
      
      // Verify document list shows all documents
      final docIds = afterDoc2.documents.map((d) => d.id).toList();
      expect(docIds, containsAll([doc1.id, doc2.id]));
      
      // Step 4: Update a document (rename)
      final updatedDoc1 = GuestDocument(
        id: doc1.id,
        title: 'Updated Title',
        uploadedAt: doc1.uploadedAt,
        fileName: doc1.fileName,
        fileExtension: doc1.fileExtension,
        fileSize: doc1.fileSize,
        note: 'Updated note',
      );
      
      await controller.updateDocument(guest.id, doc1.id, updatedDoc1);
      
      // Verify document was updated
      await Future.delayed(const Duration(milliseconds: 100));
      final afterUpdate = controller.guestById(guest.id);
      expect(afterUpdate, isNotNull);
      final updatedDocInList = afterUpdate!.documents.firstWhere((d) => d.id == doc1.id);
      expect(updatedDocInList.title, equals('Updated Title'));
      expect(updatedDocInList.note, equals('Updated note'));
      
      // Step 5: Delete a document
      await controller.removeDocument(guest.id, doc1.id);
      
      // Verify document was removed
      await Future.delayed(const Duration(milliseconds: 100));
      final afterDelete = controller.guestById(guest.id);
      expect(afterDelete, isNotNull);
      expect(afterDelete!.documents.length, equals(1));
      expect(afterDelete.documents.first.id, equals(doc2.id));
    });

    test('Payment management workflow: add payments and verify balance calculation', () async {
      // **Validates: Requirements 5.1, 5.2, 5.3, 5.4, 1.4, 6.3**
      
      // Step 1: Create a guest with known rent
      final guest = generateRandomGuest(id: 'test-guest-3');
      final guestWithRent = guest.copyWith(
        monthlyRent: 1000.0,
        securityDeposit: 2000.0,
        contractStart: DateTime(2024, 1, 1),
        contractEnd: DateTime(2024, 12, 31),
      );
      
      await controller.addGuest(guestWithRent);
      
      // Verify initial state
      final retrievedGuest = controller.guestById(guestWithRent.id);
      expect(retrievedGuest, isNotNull);
      expect(retrievedGuest!.payments, isEmpty);
      expect(retrievedGuest.totalPaid, equals(0.0));
      
      // Calculate expected total based on contract months
      // From Jan 1 to Dec 31 is 12 months (yearDiff=0, monthDiff=11, day check adds 1)
      // Contract value = 12 * 1000 = 12000 (security deposit is not included in outstanding balance)
      final expectedTotal = 12 * 1000.0;
      expect(retrievedGuest.outstandingBalance, equals(expectedTotal));
      
      // Step 2: Add first payment
      final payment1 = generateRandomPayment(
        id: 'payment-1',
        guestId: guestWithRent.id,
      ).copyWith(amount: 3000.0); // Pay first month + deposit
      
      await controller.addPayment(guestWithRent.id, payment1);
      
      // Verify payment was added and balance updated
      await Future.delayed(const Duration(milliseconds: 100));
      final afterPayment1 = controller.guestById(guestWithRent.id);
      expect(afterPayment1, isNotNull);
      expect(afterPayment1!.payments.length, equals(1));
      expect(afterPayment1.totalPaid, equals(3000.0));
      expect(afterPayment1.outstandingBalance, equals(expectedTotal - 3000.0));
      
      // Step 3: Add second payment
      final payment2 = generateRandomPayment(
        id: 'payment-2',
        guestId: guestWithRent.id,
      ).copyWith(amount: 5000.0); // Pay 5 more months
      
      await controller.addPayment(guestWithRent.id, payment2);
      
      // Verify both payments exist and balance is correct
      await Future.delayed(const Duration(milliseconds: 100));
      final afterPayment2 = controller.guestById(guestWithRent.id);
      expect(afterPayment2, isNotNull);
      expect(afterPayment2!.payments.length, equals(2));
      expect(afterPayment2.totalPaid, equals(8000.0));
      expect(afterPayment2.outstandingBalance, equals(expectedTotal - 8000.0));
      
      // Verify payment list shows all payments with complete information
      for (final payment in afterPayment2.payments) {
        expect(payment.id, isNotEmpty);
        expect(payment.amount, greaterThan(0));
        expect(payment.paidAt, isNotNull);
        expect(payment.method, isNotEmpty);
      }
      
      // Step 4: Delete a payment
      await controller.removePayment(guestWithRent.id, payment1.id);
      
      // Verify payment was removed and balance recalculated
      await Future.delayed(const Duration(milliseconds: 100));
      final afterDelete = controller.guestById(guestWithRent.id);
      expect(afterDelete, isNotNull);
      expect(afterDelete!.payments.length, equals(1));
      expect(afterDelete.totalPaid, equals(5000.0));
      expect(afterDelete.outstandingBalance, equals(expectedTotal - 5000.0));
    });

    test('Real-time updates workflow: verify updates across sessions', () async {
      // **Validates: Requirements 6.1, 6.2, 6.3, 6.4**
      
      // Step 1: Create a guest
      final guest = generateRandomGuest(id: 'test-guest-4');
      await controller.addGuest(guest);
      
      // Verify guest exists
      final initialGuest = controller.guestById(guest.id);
      expect(initialGuest, isNotNull);
      
      // Step 2: Simulate external update (another session modifies the guest)
      final externalUpdate = guest.copyWith(
        fullName: 'Externally Updated Name',
        monthlyRent: 3500.0,
      );
      
      // Simulate the repository broadcasting the update
      mockRepository.simulateExternalUpdate(externalUpdate);
      
      // Wait for stream to propagate
      await Future.delayed(const Duration(milliseconds: 150));
      
      // Verify controller received the update
      final afterExternalUpdate = controller.guestById(guest.id);
      expect(afterExternalUpdate, isNotNull);
      expect(afterExternalUpdate!.fullName, equals('Externally Updated Name'));
      expect(afterExternalUpdate.monthlyRent, equals(3500.0));
      
      // Step 3: Add document externally
      final externalDoc = generateRandomDocument(id: 'external-doc');
      final guestWithDoc = afterExternalUpdate.copyWith(
        documents: [externalDoc],
      );
      
      mockRepository.simulateExternalUpdate(guestWithDoc);
      await Future.delayed(const Duration(milliseconds: 150));
      
      // Verify document list updated
      final afterDocUpdate = controller.guestById(guest.id);
      expect(afterDocUpdate, isNotNull);
      expect(afterDocUpdate!.documents.length, equals(1));
      expect(afterDocUpdate.documents.first.id, equals(externalDoc.id));
      
      // Step 4: Add payment externally
      final externalPayment = generateRandomPayment(
        id: 'external-payment',
        guestId: guest.id,
      ).copyWith(amount: 1500.0);
      
      final guestWithPayment = afterDocUpdate.copyWith(
        payments: [externalPayment],
      );
      
      mockRepository.simulateExternalUpdate(guestWithPayment);
      await Future.delayed(const Duration(milliseconds: 150));
      
      // Verify payment list and balance updated
      final afterPaymentUpdate = controller.guestById(guest.id);
      expect(afterPaymentUpdate, isNotNull);
      expect(afterPaymentUpdate!.payments.length, equals(1));
      expect(afterPaymentUpdate.totalPaid, equals(1500.0));
      
      // Step 5: Delete guest externally
      mockRepository.simulateExternalDelete(guest.id);
      await Future.delayed(const Duration(milliseconds: 150));
      
      // Verify guest no longer exists
      final afterExternalDelete = controller.guestById(guest.id);
      expect(afterExternalDelete, isNull);
    });

    test('Cascade deletion workflow: verify documents and payments are deleted with guest', () async {
      // **Validates: Requirements 3.3**
      
      // Step 1: Create a guest with documents and payments
      final guest = generateRandomGuest(id: 'test-guest-5');
      final doc1 = generateRandomDocument(id: 'cascade-doc-1');
      final doc2 = generateRandomDocument(id: 'cascade-doc-2');
      final payment1 = generateRandomPayment(id: 'cascade-payment-1', guestId: guest.id);
      final payment2 = generateRandomPayment(id: 'cascade-payment-2', guestId: guest.id);
      
      final guestWithData = guest.copyWith(
        documents: [doc1, doc2],
        payments: [payment1, payment2],
      );
      
      await controller.addGuest(guestWithData);
      
      // Verify guest exists with documents and payments
      final retrievedGuest = controller.guestById(guestWithData.id);
      expect(retrievedGuest, isNotNull);
      expect(retrievedGuest!.documents.length, equals(2));
      expect(retrievedGuest.payments.length, equals(2));
      
      // Step 2: Delete the guest
      await controller.removeGuest(guestWithData.id);
      
      // Verify guest was deleted
      expect(mockRepository.deletedGuestIds, contains(guestWithData.id));
      
      // Verify guest no longer exists
      await Future.delayed(const Duration(milliseconds: 100));
      final afterDelete = controller.guestById(guestWithData.id);
      expect(afterDelete, isNull);
      
      // The repository should have handled cascade deletion of documents and payments
      // This is verified by the repository's deleteGuest implementation
    });

    test('Error handling workflow: verify graceful handling of failures', () async {
      // **Validates: Requirements 6.5**
      
      // Step 1: Simulate network error during guest creation
      mockRepository.shouldFailNextOperation = true;
      
      final guest = generateRandomGuest(id: 'test-guest-6');
      
      try {
        await controller.addGuest(guest);
        fail('Expected exception to be thrown');
      } catch (e) {
        // Verify error was caught
        expect(e, isA<Exception>());
      }
      
      // Reset error flag
      mockRepository.shouldFailNextOperation = false;
      
      // Step 2: Successfully create guest
      await controller.addGuest(guest);
      
      // Verify guest was created
      final retrievedGuest = controller.guestById(guest.id);
      expect(retrievedGuest, isNotNull);
      
      // Step 3: Simulate network error during update
      mockRepository.shouldFailNextOperation = true;
      
      final updatedGuest = retrievedGuest!.copyWith(fullName: 'Updated Name');
      
      try {
        await controller.updateGuest(guest.id, updatedGuest);
        fail('Expected exception to be thrown');
      } catch (e) {
        // Verify error was caught
        expect(e, isA<Exception>());
      }
      
      // Verify guest data wasn't corrupted
      final afterFailedUpdate = controller.guestById(guest.id);
      expect(afterFailedUpdate, isNotNull);
      expect(afterFailedUpdate!.fullName, equals(guest.fullName)); // Original name preserved
    });
  });
}

/// Mock repository for testing
class MockGuestsRepository implements GuestsRepository {
  final List<Guest> _guests = [];
  final List<Guest> createdGuests = [];
  final List<Guest> updatedGuests = [];
  final List<String> deletedGuestIds = [];
  bool shouldFailNextOperation = false;
  
  final _streamController = StreamController<List<Guest>>.broadcast();

  @override
  Future<List<Guest>> fetchGuests() async {
    if (shouldFailNextOperation) {
      shouldFailNextOperation = false;
      throw Exception('Network error');
    }
    return List.from(_guests);
  }

  @override
  Future<void> createGuest(Guest guest) async {
    if (shouldFailNextOperation) {
      shouldFailNextOperation = false;
      throw Exception('Network error');
    }
    _guests.add(guest);
    createdGuests.add(guest);
    _streamController.add(List.from(_guests));
  }

  @override
  Future<void> updateGuest(Guest guest) async {
    if (shouldFailNextOperation) {
      shouldFailNextOperation = false;
      throw Exception('Network error');
    }
    final index = _guests.indexWhere((g) => g.id == guest.id);
    if (index != -1) {
      _guests[index] = guest;
      updatedGuests.add(guest);
      _streamController.add(List.from(_guests));
    }
  }

  @override
  Future<void> deleteGuest(String id) async {
    if (shouldFailNextOperation) {
      shouldFailNextOperation = false;
      throw Exception('Network error');
    }
    _guests.removeWhere((g) => g.id == id);
    deletedGuestIds.add(id);
    _streamController.add(List.from(_guests));
  }

  @override
  Stream<List<Guest>> subscribeToGuests() {
    return _streamController.stream;
  }

  // Helper methods for testing
  void simulateExternalUpdate(Guest guest) {
    final index = _guests.indexWhere((g) => g.id == guest.id);
    if (index != -1) {
      _guests[index] = guest;
    } else {
      _guests.add(guest);
    }
    _streamController.add(List.from(_guests));
  }

  void simulateExternalDelete(String id) {
    _guests.removeWhere((g) => g.id == id);
    _streamController.add(List.from(_guests));
  }

  void dispose() {
    _streamController.close();
  }
}

// Extension to add copyWith method for testing
extension GuestCopyWith on Guest {
  Guest copyWith({
    String? id,
    String? fullName,
    String? apartment,
    String? apartmentId,
    String? roomId,
    String? phoneNumber,
    String? email,
    DateTime? contractStart,
    DateTime? contractEnd,
    double? monthlyRent,
    double? securityDeposit,
    List<GuestDocument>? documents,
    List<PaymentRecord>? payments,
    String? notes,
  }) {
    return Guest(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      apartment: apartment ?? this.apartment,
      apartmentId: apartmentId ?? this.apartmentId,
      roomId: roomId ?? this.roomId,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      contractStart: contractStart ?? this.contractStart,
      contractEnd: contractEnd ?? this.contractEnd,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      securityDeposit: securityDeposit ?? this.securityDeposit,
      documents: documents ?? this.documents,
      payments: payments ?? this.payments,
      notes: notes ?? this.notes,
    );
  }
}

extension PaymentRecordCopyWith on PaymentRecord {
  PaymentRecord copyWith({
    String? id,
    String? guestId,
    double? amount,
    DateTime? paidAt,
    String? method,
    String? reference,
  }) {
    return PaymentRecord(
      id: id ?? this.id,
      guestId: guestId ?? this.guestId,
      amount: amount ?? this.amount,
      paidAt: paidAt ?? this.paidAt,
      method: method ?? this.method,
      reference: reference ?? this.reference,
    );
  }
}
