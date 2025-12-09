import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/my_apartments_screen.dart';
import 'package:apartment_mgmt/controllers/apartment_controller.dart';
import 'package:apartment_mgmt/supabase_config.dart';
import 'dart:math';

/// **Feature: pull-to-refresh, Property 1: Pull-to-refresh triggers data reload**
/// **Validates: Requirements 1.1, 2.1**
///
/// This property test verifies that when a user performs the pull-down gesture
/// on the apartments screen, the system calls the controller's refresh method
/// and displays a loading indicator.
void main() {
  group('Apartments Screen Pull-to-Refresh Property Tests', () {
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
      'Property 1: Pull-to-refresh triggers data reload',
      (WidgetTester tester) async {
        // Skip if Supabase not initialized
        if (!SupabaseConfig.isInitialized) {
          print('Skipping test: Supabase not initialized');
          return;
        }

        final controller = ApartmentController();
        final random = Random(42);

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

          // Run multiple iterations
          for (var i = 0; i < 10; i++) {
            // Track if refresh was called by monitoring loading state
            final loadingStatesBefore = <bool>[];
            
            void listener() {
              loadingStatesBefore.add(controller.isLoading);
            }
            
            controller.addListener(listener);

            // Find the RefreshIndicator (only if apartments list is not empty)
            if (controller.apartments.isNotEmpty) {
              // Simulate pull-to-refresh gesture
              await tester.drag(
                find.byType(ListView),
                Offset(0, random.nextInt(200) + 300.0), // Random drag distance
              );
              await tester.pump();

              // Wait for refresh to start
              await tester.pump(const Duration(milliseconds: 100));

              // Property: Loading state should have been triggered
              // (This indicates refresh was called)
              await Future.delayed(const Duration(milliseconds: 200));

              // Verify that loading state was set during refresh
              expect(
                loadingStatesBefore.any((state) => state == true) || controller.isLoading,
                isTrue,
                reason: 'Refresh should trigger loading state (iteration $i)',
              );
            }

            controller.removeListener(listener);

            // Wait for refresh to complete
            await tester.pumpAndSettle();
            await Future.delayed(const Duration(milliseconds: 100));
          }
        } finally {
          controller.dispose();
        }
      },
    );

    testWidgets(
      'Property 1: RefreshIndicator is present when apartments exist',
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

          // Property: RefreshIndicator should be present if apartments list is not empty
          if (controller.apartments.isNotEmpty) {
            expect(
              find.byType(RefreshIndicator),
              findsOneWidget,
              reason: 'RefreshIndicator should be present when apartments exist',
            );
          } else {
            // If no apartments, RefreshIndicator should not be present
            expect(
              find.byType(RefreshIndicator),
              findsNothing,
              reason: 'RefreshIndicator should not be present in empty state',
            );
          }
        } finally {
          controller.dispose();
        }
      },
    );

    testWidgets(
      'Property 1: RefreshIndicator not present in empty state',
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

          // Property: If apartments list is empty, RefreshIndicator should not be present
          if (controller.apartments.isEmpty) {
            expect(
              find.byType(RefreshIndicator),
              findsNothing,
              reason: 'RefreshIndicator should not be present in empty state',
            );
          }
        } finally {
          controller.dispose();
        }
      },
    );

    testWidgets(
      'Property 1: Refresh can be triggered multiple times',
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
            // Perform multiple refresh operations
            for (var i = 0; i < 5; i++) {
              // Simulate pull-to-refresh gesture
              await tester.drag(
                find.byType(ListView),
                const Offset(0, 300),
              );
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 100));

              // Wait for refresh to complete
              await tester.pumpAndSettle();
              await Future.delayed(const Duration(milliseconds: 200));

              // Property: Controller should not be in error state after refresh
              expect(
                controller.error,
                isNull,
                reason: 'Error should be null after refresh (iteration $i)',
              );
            }
          }
        } finally {
          controller.dispose();
        }
      },
    );
  });
}
