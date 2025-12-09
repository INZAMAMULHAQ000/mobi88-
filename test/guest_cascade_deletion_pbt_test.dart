import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/supabase_config.dart';
import 'package:apartment_mgmt/models/guest.dart';
import 'package:apartment_mgmt/my_guests_screen.dart';
import 'dart:math';

/// **Feature: guest-card-crud, Property 6: Cascade deletion removes all related data**
/// **Validates: Requirements 3.3**
///
/// This property test verifies that when a guest is deleted, all associated
/// documents and payments are also removed from the database.
void main() {
  group('Guest Cascade Deletion Property Tests', () {
    setUp(() async {
      try {
        await SupabaseConfig.initialize();
      } catch (e) {
        // Supabase not available, tests will be skipped
      }
    });

    tearDown(() async {
      // Cleanup is handled by cascade deletion in database
      await Future.delayed(const Duration(milliseconds: 100));
    });

    test(
        'Property 6: Cascade deletion removes all related data (with documents and payments)',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        print('Skipping test: Supabase not initialized');
        return;
      }

      final repository = GuestsRepository.instance;
      final random = Random();
      final iterations = 10; // Run multiple iterations

      for (var i = 0; i < iterations; i++) {
        // Generate random guest with documents and payments
        final guestId = 'test_guest_${DateTime.now().microsecondsSinceEpoch}_$i';
        final numDocuments = random.nextInt(5) + 1; // 1-5 documents
        final numPayments = random.nextInt(5) + 1; // 1-5 payments

        final documents = List.generate(
          numDocuments,
          (index) => GuestDocument(
            id: 'doc_${guestId}_$index',
            guestId: guestId,
            title: 'Test Document $index',
            uploadedAt: DateTime.now(),
            fileName: 'test_file_$index.pdf',
            fileExtension: 'pdf',
            fileSize: random.nextInt(10000) + 1000,
            note: 'Test note $index',
          ),
        );

        final payments = List.generate(
          numPayments,
          (index) => PaymentRecord(
            id: 'payment_${guestId}_$index',
            guestId: guestId,
            amount: (random.nextInt(10000) + 1000).toDouble(),
            paidAt: DateTime.now().subtract(Duration(days: index * 30)),
            method: 'Bank transfer',
            reference: 'REF$index',
          ),
        );

        final guest = Guest(
          id: guestId,
          fullName: 'Test Guest $i',
          apartment: 'Test Apartment',
          phoneNumber: '+2348012345${i.toString().padLeft(3, '0')}',
          email: 'test$i@example.com',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: (random.nextInt(50000) + 10000).toDouble(),
          securityDeposit: (random.nextInt(100000) + 20000).toDouble(),
          documents: documents,
          payments: payments,
          notes: 'Test notes for guest $i',
        );

        try {
          // Create the guest with documents and payments
          await repository.createGuest(guest);

          // Wait for database operations to complete
          await Future.delayed(const Duration(milliseconds: 300));

          // Verify guest exists with documents and payments
          final client = SupabaseConfig.client!;
          final guestCheck = await client
              .from('guests')
              .select()
              .eq('id', guestId)
              .maybeSingle();

          expect(guestCheck, isNotNull,
              reason: 'Guest should exist before deletion');

          final docsCheck = await client
              .from('guest_documents')
              .select()
              .eq('guest_id', guestId);

          expect(docsCheck.length, equals(numDocuments),
              reason: 'All documents should exist before deletion');

          final paymentsCheck = await client
              .from('guest_payments')
              .select()
              .eq('guest_id', guestId);

          expect(paymentsCheck.length, equals(numPayments),
              reason: 'All payments should exist before deletion');

          // Perform cascade deletion
          await repository.deleteGuest(guestId);

          // Wait for cascade deletion to complete
          await Future.delayed(const Duration(milliseconds: 500));

          // Property: Guest should be deleted
          final guestAfter = await client
              .from('guests')
              .select()
              .eq('id', guestId)
              .maybeSingle();

          expect(guestAfter, isNull,
              reason: 'Guest should be deleted after cascade deletion');

          // Property: All documents should be removed after cascade deletion
          final docsAfter = await client
              .from('guest_documents')
              .select()
              .eq('guest_id', guestId);

          expect(
            docsAfter.length,
            equals(0),
            reason: 'All documents should be deleted after cascade deletion',
          );

          // Property: All payments should be removed after cascade deletion
          final paymentsAfter = await client
              .from('guest_payments')
              .select()
              .eq('guest_id', guestId);

          expect(
            paymentsAfter.length,
            equals(0),
            reason: 'All payments should be deleted after cascade deletion',
          );
        } finally {
          // Cleanup: Ensure guest is deleted even if test fails
          try {
            await repository.deleteGuest(guestId);
          } catch (e) {
            // Ignore errors during cleanup
          }
        }
      }
    });

    test(
        'Property 6: Cascade deletion handles guests with no documents or payments',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        print('Skipping test: Supabase not initialized');
        return;
      }

      final repository = GuestsRepository.instance;
      final random = Random();
      final iterations = 5;

      for (var i = 0; i < iterations; i++) {
        final guestId =
            'test_guest_empty_${DateTime.now().microsecondsSinceEpoch}_$i';

        final guest = Guest(
          id: guestId,
          fullName: 'Test Guest Empty $i',
          apartment: 'Test Apartment',
          phoneNumber: '+2348012345${i.toString().padLeft(3, '0')}',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: (random.nextInt(50000) + 10000).toDouble(),
          securityDeposit: (random.nextInt(100000) + 20000).toDouble(),
          documents: const [], // No documents
          payments: const [], // No payments
        );

        try {
          // Create the guest without documents or payments
          await repository.createGuest(guest);

          // Wait for database operations to complete
          await Future.delayed(const Duration(milliseconds: 300));

          // Verify guest exists
          final client = SupabaseConfig.client!;
          final guestCheck = await client
              .from('guests')
              .select()
              .eq('id', guestId)
              .maybeSingle();

          expect(guestCheck, isNotNull,
              reason: 'Guest should exist before deletion');

          // Perform cascade deletion
          await repository.deleteGuest(guestId);

          // Wait for deletion to complete
          await Future.delayed(const Duration(milliseconds: 500));

          // Property: Guest should be deleted even without related data
          final guestAfter = await client
              .from('guests')
              .select()
              .eq('id', guestId)
              .maybeSingle();

          expect(guestAfter, isNull,
              reason:
                  'Guest should be deleted even without documents or payments');
        } finally {
          // Cleanup
          try {
            await repository.deleteGuest(guestId);
          } catch (e) {
            // Ignore errors during cleanup
          }
        }
      }
    });

    test('Property 6: Cascade deletion handles guests with only documents',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        print('Skipping test: Supabase not initialized');
        return;
      }

      final repository = GuestsRepository.instance;
      final random = Random();
      final iterations = 5;

      for (var i = 0; i < iterations; i++) {
        final guestId =
            'test_guest_docs_${DateTime.now().microsecondsSinceEpoch}_$i';
        final numDocuments = random.nextInt(5) + 1;

        final documents = List.generate(
          numDocuments,
          (index) => GuestDocument(
            id: 'doc_${guestId}_$index',
            guestId: guestId,
            title: 'Test Document $index',
            uploadedAt: DateTime.now(),
            fileName: 'test_file_$index.pdf',
            fileExtension: 'pdf',
            fileSize: random.nextInt(10000) + 1000,
          ),
        );

        final guest = Guest(
          id: guestId,
          fullName: 'Test Guest Docs $i',
          apartment: 'Test Apartment',
          phoneNumber: '+2348012345${i.toString().padLeft(3, '0')}',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: (random.nextInt(50000) + 10000).toDouble(),
          securityDeposit: (random.nextInt(100000) + 20000).toDouble(),
          documents: documents,
          payments: const [], // No payments
        );

        try {
          await repository.createGuest(guest);
          await Future.delayed(const Duration(milliseconds: 300));

          final client = SupabaseConfig.client!;

          // Verify documents exist
          final docsCheck = await client
              .from('guest_documents')
              .select()
              .eq('guest_id', guestId);

          expect(docsCheck.length, equals(numDocuments),
              reason: 'All documents should exist before deletion');

          // Perform cascade deletion
          await repository.deleteGuest(guestId);
          await Future.delayed(const Duration(milliseconds: 500));

          // Property: All documents should be removed
          final docsAfter = await client
              .from('guest_documents')
              .select()
              .eq('guest_id', guestId);

          expect(docsAfter.length, equals(0),
              reason: 'All documents should be deleted with guest');
        } finally {
          try {
            await repository.deleteGuest(guestId);
          } catch (e) {
            // Ignore
          }
        }
      }
    });

    test('Property 6: Cascade deletion handles guests with only payments',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        print('Skipping test: Supabase not initialized');
        return;
      }

      final repository = GuestsRepository.instance;
      final random = Random();
      final iterations = 5;

      for (var i = 0; i < iterations; i++) {
        final guestId =
            'test_guest_payments_${DateTime.now().microsecondsSinceEpoch}_$i';
        final numPayments = random.nextInt(5) + 1;

        final payments = List.generate(
          numPayments,
          (index) => PaymentRecord(
            id: 'payment_${guestId}_$index',
            guestId: guestId,
            amount: (random.nextInt(10000) + 1000).toDouble(),
            paidAt: DateTime.now().subtract(Duration(days: index * 30)),
            method: 'Bank transfer',
          ),
        );

        final guest = Guest(
          id: guestId,
          fullName: 'Test Guest Payments $i',
          apartment: 'Test Apartment',
          phoneNumber: '+2348012345${i.toString().padLeft(3, '0')}',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: (random.nextInt(50000) + 10000).toDouble(),
          securityDeposit: (random.nextInt(100000) + 20000).toDouble(),
          documents: const [], // No documents
          payments: payments,
        );

        try {
          await repository.createGuest(guest);
          await Future.delayed(const Duration(milliseconds: 300));

          final client = SupabaseConfig.client!;

          // Verify payments exist
          final paymentsCheck = await client
              .from('guest_payments')
              .select()
              .eq('guest_id', guestId);

          expect(paymentsCheck.length, equals(numPayments),
              reason: 'All payments should exist before deletion');

          // Perform cascade deletion
          await repository.deleteGuest(guestId);
          await Future.delayed(const Duration(milliseconds: 500));

          // Property: All payments should be removed
          final paymentsAfter = await client
              .from('guest_payments')
              .select()
              .eq('guest_id', guestId);

          expect(paymentsAfter.length, equals(0),
              reason: 'All payments should be deleted with guest');
        } finally {
          try {
            await repository.deleteGuest(guestId);
          } catch (e) {
            // Ignore
          }
        }
      }
    });
  });
}
