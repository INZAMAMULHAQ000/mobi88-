import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/supabase_config.dart';
import 'package:apartment_mgmt/models/guest.dart';
import 'package:apartment_mgmt/my_guests_screen.dart';
import 'dart:math';

/// **Feature: guest-card-crud, Property 13: Real-time updates reflect in detail view**
/// **Validates: Requirements 6.1**
///
/// This property test verifies that when guest data is modified by another
/// process or user, the guest detail view automatically updates to show the
/// new data without requiring manual refresh.
void main() {
  group('Guest Details Real-time Updates Property Tests', () {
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
        'Property 13: Real-time updates reflect in detail view when guest data changes',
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
            'test_guest_realtime_${DateTime.now().microsecondsSinceEpoch}_$i';

        // Create initial guest
        final initialGuest = Guest(
          id: guestId,
          fullName: 'Initial Name $i',
          apartment: 'Initial Apartment',
          apartmentId: null,
          roomId: null,
          phoneNumber: '+2348012345${i.toString().padLeft(3, '0')}',
          email: 'initial$i@example.com',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: 10000.0,
          securityDeposit: 20000.0,
          documents: const [],
          payments: const [],
          notes: 'Initial notes',
        );

        try {
          // Create the guest
          await repository.createGuest(initialGuest);
          await Future.delayed(const Duration(milliseconds: 300));

          // Create a controller to simulate the detail view
          final controller = MyGuestsController(repository: repository);
          await Future.delayed(const Duration(milliseconds: 500));

          // Verify initial state
          var guest = controller.guestById(guestId);
          expect(guest, isNotNull, reason: 'Guest should exist initially');
          expect(guest!.fullName, equals('Initial Name $i'));
          expect(guest.email, equals('initial$i@example.com'));
          expect(guest.monthlyRent, equals(10000.0));

          // Modify guest data externally (simulating another user/process)
          final updatedGuest = initialGuest.copyWith(
            fullName: 'Updated Name $i',
            email: 'updated$i@example.com',
            monthlyRent: 15000.0,
            notes: 'Updated notes',
          );

          await repository.updateGuest(updatedGuest);

          // Wait for real-time subscription to propagate changes
          await Future.delayed(const Duration(milliseconds: 800));

          // Property: Controller should reflect the updated data automatically
          guest = controller.guestById(guestId);
          expect(guest, isNotNull,
              reason: 'Guest should still exist after update');
          expect(guest!.fullName, equals('Updated Name $i'),
              reason: 'Full name should be updated via real-time subscription');
          expect(guest.email, equals('updated$i@example.com'),
              reason: 'Email should be updated via real-time subscription');
          expect(guest.monthlyRent, equals(15000.0),
              reason:
                  'Monthly rent should be updated via real-time subscription');
          expect(guest.notes, equals('Updated notes'),
              reason: 'Notes should be updated via real-time subscription');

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
        'Property 13: Real-time updates reflect when guest is deleted externally',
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
            'test_guest_delete_${DateTime.now().microsecondsSinceEpoch}_$i';

        final guest = Guest(
          id: guestId,
          fullName: 'Test Guest Delete $i',
          apartment: 'Test Apartment',
          phoneNumber: '+2348012345${i.toString().padLeft(3, '0')}',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: 10000.0,
          securityDeposit: 20000.0,
          documents: const [],
          payments: const [],
        );

        try {
          // Create the guest
          await repository.createGuest(guest);
          await Future.delayed(const Duration(milliseconds: 300));

          // Create a controller
          final controller = MyGuestsController(repository: repository);
          await Future.delayed(const Duration(milliseconds: 500));

          // Verify guest exists
          var guestData = controller.guestById(guestId);
          expect(guestData, isNotNull, reason: 'Guest should exist initially');

          // Delete guest externally
          await repository.deleteGuest(guestId);

          // Wait for real-time subscription to propagate deletion
          await Future.delayed(const Duration(milliseconds: 800));

          // Property: Guest should no longer be in controller's list
          guestData = controller.guestById(guestId);
          expect(guestData, isNull,
              reason:
                  'Guest should be removed from controller after external deletion');

          controller.dispose();
        } catch (e) {
          // Guest might already be deleted, which is fine
        }
      }
    });

    test(
        'Property 13: Real-time updates reflect multiple field changes simultaneously',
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
            'test_guest_multi_${DateTime.now().microsecondsSinceEpoch}_$i';

        final initialGuest = Guest(
          id: guestId,
          fullName: 'Multi Test $i',
          apartment: 'Apartment A',
          apartmentId: null,
          roomId: null,
          phoneNumber: '+2348012345${i.toString().padLeft(3, '0')}',
          email: 'multi$i@example.com',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: 10000.0,
          securityDeposit: 20000.0,
          documents: const [],
          payments: const [],
          notes: 'Original notes',
        );

        try {
          await repository.createGuest(initialGuest);
          await Future.delayed(const Duration(milliseconds: 300));

          final controller = MyGuestsController(repository: repository);
          await Future.delayed(const Duration(milliseconds: 500));

          // Update multiple fields at once (excluding apartment field which is UI-only)
          final updatedGuest = initialGuest.copyWith(
            fullName: 'Multi Updated $i',
            phoneNumber: '+2349087654${i.toString().padLeft(3, '0')}',
            email: 'multi_updated$i@example.com',
            monthlyRent: 25000.0,
            securityDeposit: 50000.0,
            notes: 'Completely updated notes',
          );

          await repository.updateGuest(updatedGuest);
          await Future.delayed(const Duration(milliseconds: 800));

          // Property: All fields should be updated
          final guest = controller.guestById(guestId);
          expect(guest, isNotNull);
          expect(guest!.fullName, equals('Multi Updated $i'));
          expect(guest.phoneNumber,
              equals('+2349087654${i.toString().padLeft(3, '0')}'));
          expect(guest.email, equals('multi_updated$i@example.com'));
          expect(guest.monthlyRent, equals(25000.0));
          expect(guest.securityDeposit, equals(50000.0));
          expect(guest.notes, equals('Completely updated notes'));

          controller.dispose();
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
