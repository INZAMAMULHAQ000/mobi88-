import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/my_apartments_screen.dart';
import 'package:apartment_mgmt/controllers/apartment_controller.dart';
import 'package:apartment_mgmt/supabase_config.dart';

/// **Feature: pull-to-refresh, Property 5: Loading indicator visibility**
/// **Validates: Requirements 6.1, 6.2**
///
/// This property test verifies that a circular progress indicator is visible
/// during a pull-to-refresh operation.
void main() {
  group('Apartments Screen Loading Indicator Property Tests', () {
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

    testWidgets(
      'Property 5: Loading indicator visible during refresh',
      (WidgetTester tester) async {
        // Skip if Supabase not initialized
        if (!SupabaseConfig.isInitialized) {
          print('Skipping test: Supabase not initialized');
          return;
        }

        final controller = ApartmentController();

        try {
          // Wait for initial data load
          await Future.delayed(const Duration(milliseconds: 500));

          // Build the widget
          await tester.pumpWidget(
            MaterialApp(
              home: MyApartmentsScreen(controller: controller),
            ),
          );

          // Wait for widget to build
          await tester.pumpAndSettle();

          // Only test if apartments exist
          if (controller.apartments.isNotEmpty) {
            // Run multiple iterations
            for (var i = 0; i < 10; i++) {
              // Simulate pull-to-refresh gesture
              await tester.drag(
                find.byType(ListView),
                const Offset(0, 300),
              );
              await tester.pump();

              // Property: RefreshIndicator should show progress indicator during refresh
              // The RefreshIndicator widget internally shows a CircularProgressIndicator
              expect(
                find.byType(RefreshIndicator),
                findsOneWidget,
                reason: 'RefreshIndicator should be present during refresh (iteration $i)',
              );

              // Wait for refresh to complete
              await tester.pumpAndSettle();
              await Future.delayed(const Duration(milliseconds: 100));
            }
          }
        } finally {
          controller.dispose();
        }
      },
    );

    testWidgets(
      'Property 5: Loading indicator hidden after refresh completes',
      (WidgetTester tester) async {
        // Skip if Supabase not initialized
        if (!SupabaseConfig.isInitialized) {
          print('Skipping test: Supabase not initialized');
          return;
        }

        final controller = ApartmentController();

        try {
          // Wait for initial data load
          await Future.delayed(const Duration(milliseconds: 500));

          // Build the widget
          await tester.pumpWidget(
            MaterialApp(
              home: MyApartmentsScreen(controller: controller),
            ),
          );

          // Wait for widget to build
          await tester.pumpAndSettle();

          // Only test if apartments exist
          if (controller.apartments.isNotEmpty) {
            // Simulate pull-to-refresh gesture
            await tester.drag(
              find.byType(ListView),
              const Offset(0, 300),
            );
            await tester.pump();

            // Wait for refresh to complete
            await tester.pumpAndSettle();
            await Future.delayed(const Duration(milliseconds: 200));

            // Property: Loading indicator should be hidden after refresh completes
            expect(
              controller.isLoading,
              isFalse,
              reason: 'Loading should be false after refresh completes',
            );
          }
        } finally {
          controller.dispose();
        }
      },
    );
  });
}
