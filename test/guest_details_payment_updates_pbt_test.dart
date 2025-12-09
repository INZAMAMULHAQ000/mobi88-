import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/supabase_config.dart';
import 'package:apartment_mgmt/models/guest.dart';
import 'package:apartment_mgmt/my_guests_screen.dart';
import 'dart:math';

/// **Feature: guest-card-crud, Property 12: Payment creation updates balance**
/// **Validates: Requirements 5.4**
///
/// This property test verifies that when a valid payment is submitted, the system
/// creates a new payment record and the outstanding balance is recalculated to
/// reflect the new payment.
void main() {
  group('Guest Details Payment Updates Property Tests', () {
    setUp(() async {
      try {
        await SupabaseConfig.initialize();
      } catch (e) {
        // Supabase not available, tests will be skipped
      }
    });

    tearDown(() async {
      await Future.delayed(const Duration(milliseconds: 100));
    });

    test(
        'Property 12: Payment creation updates balance and payment list',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        // ignore: avoid_print
        print('Skipping test: Supabase not initialized');
        return;
      }

      final repository = GuestsRepository.instance;
      final random = Random();
      final iterations = 10;

      for (var i = 0; i < iterations; i++) {
        final guestId =
            'test_guest_payment_${DateTime.now().microsecondsSinceEpoch}_$i';

        // Create guest with no payments initially
        final monthlyRent = (random.nextInt(50000) + 10000).toDouble();
        final contractMonths = 12;
        final totalContractValue = monthlyRent * contractMonths;

        final guest = Guest(
          id: guestId,
          fullName: 'Test Guest Payment $i',
          apartment: 'Test Apartment',
          apartmentId: null,
          roomId: null,
          phoneNumber: '+2348012345${i.toString().padLeft(3, '0')}',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: monthlyRent,
          securityDeposit: 20000.0,
          documents: const [],
          payments: const [],
        );

        try {
          await repository.createGuest(guest);
          await Future.delayed(const Duration(milliseconds: 300));

          final controller = MyGuestsController(repository: repository);
          await Future.delayed(const Duration(milliseconds: 500));

          // Verify initial state - no payments, full outstanding balance
          var currentGuest = controller.guestById(guestId);
          expect(currentGuest, isNotNull);
          expect(currentGuest!.payments.length, equals(0),
              reason: 'Guest should have no payments initially');
          expect(currentGuest.totalPaid, equals(0.0),
              reason: 'Total paid should be 0 initially');
          
          final initialOutstanding = currentGuest.outstandingBalance;
          expect(initialOutstanding, greaterThan(0),
              reason: 'Outstanding balance should be positive initially');

          // Add a payment
          final paymentAmount = monthlyRent;
          final newPayment = PaymentRecord(
            id: 'payment_${guestId}_1',
            guestId: guestId,
            amount: paymentAmount,
            paidAt: DateTime.now(),
            method: 'Bank transfer',
            reference: 'REF$i',
          );

          await controller.addPayment(guestId, newPayment);

          // Wait for real-time update
          await Future.delayed(const Duration(milliseconds: 800));

          // Property: Payment list should be updated
          currentGuest = controller.guestById(guestId);
          expect(currentGuest, isNotNull);
          expect(currentGuest!.payments.length, equals(1),
              reason: 'Payment list should have one payment after adding');
          expect(currentGuest.payments.first.id, equals('payment_${guestId}_1'));
          expect(currentGuest.payments.first.amount, equals(paymentAmount));

          // Property: Total paid should be updated
          expect(currentGuest.totalPaid, equals(paymentAmount),
              reason: 'Total paid should equal the payment amount');

          // Property: Outstanding balance should be recalculated
          final newOutstanding = currentGuest.outstandingBalance;
          expect(newOutstanding, equals(initialOutstanding - paymentAmount),
              reason: 'Outstanding balance should decrease by payment amount');

          controller.dispose();
        } finally {
          try {
            await repository.deleteGuest(guestId);
          } catch (e) {
            // Ignore cleanup errors
          }
        }
      }
    });

    test(
        'Property 12: Multiple payments correctly update balance',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        // ignore: avoid_print
        print('Skipping test: Supabase not initialized');
        return;
      }

      final repository = GuestsRepository.instance;
      final random = Random();
      final iterations = 5;

      for (var i = 0; i < iterations; i++) {
        final guestId =
            'test_guest_multi_payment_${DateTime.now().microsecondsSinceEpoch}_$i';

        final monthlyRent = 15000.0;
        final guest = Guest(
          id: guestId,
          fullName: 'Test Guest Multi Payment $i',
          apartment: 'Test Apartment',
          apartmentId: null,
          roomId: null,
          phoneNumber: '+2348012345${i.toString().padLeft(3, '0')}',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: monthlyRent,
          securityDeposit: 20000.0,
          documents: const [],
          payments: const [],
        );

        try {
          await repository.createGuest(guest);
          await Future.delayed(const Duration(milliseconds: 300));

          final controller = MyGuestsController(repository: repository);
          await Future.delayed(const Duration(milliseconds: 500));

          var currentGuest = controller.guestById(guestId);
          final initialOutstanding = currentGuest!.outstandingBalance;

          // Add first payment
          final payment1 = PaymentRecord(
            id: 'payment_${guestId}_1',
            guestId: guestId,
            amount: monthlyRent,
            paidAt: DateTime.now(),
            method: 'Bank transfer',
          );

          await controller.addPayment(guestId, payment1);
          await Future.delayed(const Duration(milliseconds: 800));

          currentGuest = controller.guestById(guestId);
          expect(currentGuest!.payments.length, equals(1));
          expect(currentGuest.totalPaid, equals(monthlyRent));

          // Add second payment
          final payment2 = PaymentRecord(
            id: 'payment_${guestId}_2',
            guestId: guestId,
            amount: monthlyRent,
            paidAt: DateTime.now(),
            method: 'Cash',
          );

          await controller.addPayment(guestId, payment2);
          await Future.delayed(const Duration(milliseconds: 800));

          // Property: Both payments should be in the list
          currentGuest = controller.guestById(guestId);
          expect(currentGuest!.payments.length, equals(2),
              reason: 'Should have 2 payments after adding both');

          // Property: Total paid should be sum of both payments
          expect(currentGuest.totalPaid, equals(monthlyRent * 2),
              reason: 'Total paid should be sum of all payments');

          // Property: Outstanding balance should reflect both payments
          final expectedOutstanding = initialOutstanding - (monthlyRent * 2);
          expect(currentGuest.outstandingBalance, equals(expectedOutstanding),
              reason: 'Outstanding balance should reflect both payments');

          controller.dispose();
        } finally {
          try {
            await repository.deleteGuest(guestId);
          } catch (e) {
            // Ignore cleanup errors
          }
        }
      }
    });

    test(
        'Property 12: Payment deletion updates balance correctly',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        // ignore: avoid_print
        print('Skipping test: Supabase not initialized');
        return;
      }

      final repository = GuestsRepository.instance;
      final random = Random();
      final iterations = 5;

      for (var i = 0; i < iterations; i++) {
        final guestId =
            'test_guest_payment_delete_${DateTime.now().microsecondsSinceEpoch}_$i';

        final monthlyRent = 15000.0;
        
        // Create guest with initial payments
        final initialPayments = [
          PaymentRecord(
            id: 'payment_${guestId}_1',
            guestId: guestId,
            amount: monthlyRent,
            paidAt: DateTime.now(),
            method: 'Bank transfer',
          ),
          PaymentRecord(
            id: 'payment_${guestId}_2',
            guestId: guestId,
            amount: monthlyRent,
            paidAt: DateTime.now(),
            method: 'Cash',
          ),
        ];

        final guest = Guest(
          id: guestId,
          fullName: 'Test Guest Payment Delete $i',
          apartment: 'Test Apartment',
          apartmentId: null,
          roomId: null,
          phoneNumber: '+2348012345${i.toString().padLeft(3, '0')}',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: monthlyRent,
          securityDeposit: 20000.0,
          documents: const [],
          payments: initialPayments,
        );

        try {
          await repository.createGuest(guest);
          await Future.delayed(const Duration(milliseconds: 300));

          final controller = MyGuestsController(repository: repository);
          await Future.delayed(const Duration(milliseconds: 500));

          // Verify initial state - 2 payments
          var currentGuest = controller.guestById(guestId);
          expect(currentGuest!.payments.length, equals(2));
          expect(currentGuest.totalPaid, equals(monthlyRent * 2));
          
          final balanceWithTwoPayments = currentGuest.outstandingBalance;

          // Delete one payment
          await controller.removePayment(guestId, initialPayments.first.id);
          await Future.delayed(const Duration(milliseconds: 800));

          // Property: Payment list should be updated
          currentGuest = controller.guestById(guestId);
          expect(currentGuest!.payments.length, equals(1),
              reason: 'Should have 1 payment after deleting one');

          // Property: Total paid should be updated
          expect(currentGuest.totalPaid, equals(monthlyRent),
              reason: 'Total paid should reflect remaining payment only');

          // Property: Outstanding balance should increase
          expect(currentGuest.outstandingBalance,
              equals(balanceWithTwoPayments + monthlyRent),
              reason: 'Outstanding balance should increase after payment deletion');

          controller.dispose();
        } finally {
          try {
            await repository.deleteGuest(guestId);
          } catch (e) {
            // Ignore cleanup errors
          }
        }
      }
    });

    test(
        'Property 12: Balance calculation handles partial and full payments',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        // ignore: avoid_print
        print('Skipping test: Supabase not initialized');
        return;
      }

      final repository = GuestsRepository.instance;
      final random = Random();
      final iterations = 5;

      for (var i = 0; i < iterations; i++) {
        final guestId =
            'test_guest_partial_${DateTime.now().microsecondsSinceEpoch}_$i';

        final monthlyRent = 20000.0;
        final guest = Guest(
          id: guestId,
          fullName: 'Test Guest Partial $i',
          apartment: 'Test Apartment',
          apartmentId: null,
          roomId: null,
          phoneNumber: '+2348012345${i.toString().padLeft(3, '0')}',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: monthlyRent,
          securityDeposit: 20000.0,
          documents: const [],
          payments: const [],
        );

        try {
          await repository.createGuest(guest);
          await Future.delayed(const Duration(milliseconds: 300));

          final controller = MyGuestsController(repository: repository);
          await Future.delayed(const Duration(milliseconds: 500));

          var currentGuest = controller.guestById(guestId);
          final initialOutstanding = currentGuest!.outstandingBalance;

          // Add partial payment (half of monthly rent)
          final partialPayment = PaymentRecord(
            id: 'payment_${guestId}_partial',
            guestId: guestId,
            amount: monthlyRent / 2,
            paidAt: DateTime.now(),
            method: 'Bank transfer',
          );

          await controller.addPayment(guestId, partialPayment);
          await Future.delayed(const Duration(milliseconds: 800));

          // Property: Balance should reflect partial payment
          currentGuest = controller.guestById(guestId);
          expect(currentGuest!.totalPaid, equals(monthlyRent / 2));
          expect(currentGuest.outstandingBalance,
              equals(initialOutstanding - (monthlyRent / 2)),
              reason: 'Balance should reflect partial payment');

          // Add another partial payment to complete the month
          final secondPartial = PaymentRecord(
            id: 'payment_${guestId}_second',
            guestId: guestId,
            amount: monthlyRent / 2,
            paidAt: DateTime.now(),
            method: 'Cash',
          );

          await controller.addPayment(guestId, secondPartial);
          await Future.delayed(const Duration(milliseconds: 800));

          // Property: Balance should reflect both partial payments
          currentGuest = controller.guestById(guestId);
          expect(currentGuest!.totalPaid, equals(monthlyRent),
              reason: 'Total paid should equal full monthly rent');
          expect(currentGuest.outstandingBalance,
              equals(initialOutstanding - monthlyRent),
              reason: 'Balance should reflect full month payment');

          controller.dispose();
        } finally {
          try {
            await repository.deleteGuest(guestId);
          } catch (e) {
            // Ignore cleanup errors
          }
        }
      }
    });
  });
}
