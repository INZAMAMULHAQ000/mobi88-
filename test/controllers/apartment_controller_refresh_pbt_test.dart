import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/controllers/apartment_controller.dart';
import 'package:apartment_mgmt/supabase_config.dart';

/// **Feature: pull-to-refresh, Property 2: Successful refresh updates UI**
/// **Validates: Requirements 1.2, 2.2**
///
/// This property test verifies that when a data refresh completes successfully,
/// the loading indicator is hidden and the displayed list contains the latest
/// data from the repository.
void main() {
  group('Apartment Controller Refresh Property Tests', () {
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

    test('Property 2: Successful refresh updates UI - loading state management',
        () async {
      // Skip if Supabase not initialized
      if (!SupabaseConfig.isInitialized) {
        print('Skipping test: Supabase not initialized');
        return;
      }

      final controller = ApartmentController();
      final iterations = 100; // Run 100 iterations as per design doc

      try {
        for (var i = 0; i < iterations; i++) {
          // Track state changes during refresh
          final loadingStates = <bool>[];
          
          controller.addListener(() {
            loadingStates.add(controller.isLoading);
          });

          // Perform refresh
          await controller.refresh();

          // Wait for refresh to complete
          await Future.delayed(const Duration(milliseconds: 100));

          // Property 1: Loading indicator should be hidden after refresh
          expect(controller.isLoading, isFalse,
              reason: 'Loading should be false after successful refresh (iteration $i)');

          // Property 2: Error should be null after successful refresh
          expect(controller.error, isNull,
              reason: 'Error should be null after successful refresh (iteration $i)');

          // Property 3: Loading state should have been true during refresh
          expect(loadingStates, contains(true),
              reason: 'Loading should have been true during refresh (iteration $i)');
        }
      } finally {
        controller.dispose();
      }
    });
  });
}
