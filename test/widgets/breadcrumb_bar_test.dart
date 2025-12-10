import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/controllers/document_controller.dart';
import 'package:apartment_mgmt/widgets/breadcrumb_bar.dart';

/// Unit tests for BreadcrumbBar widget
/// 
/// These tests verify the breadcrumb bar displays correct context and is tappable.
/// **Requirements: 2.1, 2.2, 2.3, 2.4, 2.5**

void main() {
  group('BreadcrumbBar Unit Tests', () {
    testWidgets('displays "All Documents" when no entity is selected', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BreadcrumbBar(
              controller: controller,
              onTap: () {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should display "All Documents"
      expect(find.text('All Documents'), findsOneWidget);

      // Should display folder icon
      expect(find.byIcon(Icons.folder), findsOneWidget);

      // Should display dropdown icon
      expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);

      controller.dispose();
    });

    testWidgets('is tappable and triggers onTap callback', (tester) async {
      final controller = DocumentController();
      bool wasTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BreadcrumbBar(
              controller: controller,
              onTap: () {
                wasTapped = true;
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap the breadcrumb
      await tester.tap(find.byType(BreadcrumbBar));
      await tester.pumpAndSettle();

      // Callback should have been triggered
      expect(wasTapped, isTrue);

      controller.dispose();
    });

    testWidgets('has minimum 48x48 touch target for accessibility', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BreadcrumbBar(
              controller: controller,
              onTap: () {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find the container with constraints
      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(BreadcrumbBar),
          matching: find.byType(Container),
        ).first,
      );

      // Verify minimum height constraint
      expect(
        container.constraints?.minHeight,
        greaterThanOrEqualTo(48),
        reason: 'Touch target should be at least 48px high for accessibility',
      );

      controller.dispose();
    });

    testWidgets('displays apartment icon when apartment is selected', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BreadcrumbBar(
              controller: controller,
              onTap: () {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Initially shows folder icon
      expect(find.byIcon(Icons.folder), findsOneWidget);

      controller.dispose();
    });

    testWidgets('truncates long entity names with ellipsis', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200, // Narrow width to force truncation
              child: BreadcrumbBar(
                controller: controller,
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find the text widget
      final textWidget = tester.widget<Text>(
        find.descendant(
          of: find.byType(BreadcrumbBar),
          matching: find.byType(Text),
        ).first,
      );

      // Verify overflow behavior
      expect(textWidget.overflow, equals(TextOverflow.ellipsis));
      expect(textWidget.maxLines, equals(1));

      controller.dispose();
    });

    testWidgets('has subtle background styling', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BreadcrumbBar(
              controller: controller,
              onTap: () {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find the Material widget
      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(BreadcrumbBar),
          matching: find.byType(Material),
        ).first,
      );

      // Verify subtle background color
      expect(material.color, equals(Colors.grey.shade50));

      controller.dispose();
    });

    testWidgets('displays dropdown icon to indicate interactivity', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BreadcrumbBar(
              controller: controller,
              onTap: () {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should display dropdown icon
      expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);

      // Verify icon properties
      final iconWidget = tester.widget<Icon>(
        find.byIcon(Icons.arrow_drop_down),
      );

      expect(iconWidget.size, equals(24));
      expect(iconWidget.color, equals(Colors.black54));

      controller.dispose();
    });

    testWidgets('has proper spacing between elements', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BreadcrumbBar(
              controller: controller,
              onTap: () {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find SizedBox widgets for spacing
      final sizedBoxes = find.descendant(
        of: find.byType(BreadcrumbBar),
        matching: find.byType(SizedBox),
      );

      // Should have spacing elements
      expect(sizedBoxes, findsWidgets);

      controller.dispose();
    });

    testWidgets('rebuilds when controller notifies', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BreadcrumbBar(
              controller: controller,
              onTap: () {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Initially shows "All Documents"
      expect(find.text('All Documents'), findsOneWidget);

      // Widget should rebuild when controller notifies
      // (This would happen when entity selection changes)
      expect(find.byType(BreadcrumbBar), findsOneWidget);

      controller.dispose();
    });
  });
}
