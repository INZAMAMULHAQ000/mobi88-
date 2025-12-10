import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/document_manager_screen.dart';
import 'package:apartment_mgmt/widgets/tree_navigation_widget.dart';

/// Verification test for drawer support in DocumentManagerScreen
/// **Requirements: 1.1, 1.2, 3.1, 3.2**
void main() {
  group('DocumentManagerScreen Drawer Support', () {
    testWidgets('should display menu button on small screens', (tester) async {
      // Set small screen size
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: DocumentManagerScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Verify menu button is present
      expect(find.byIcon(Icons.menu), findsOneWidget);
      expect(find.byTooltip('Open navigation menu'), findsOneWidget);
    });

    testWidgets('should not display menu button on wide screens', (tester) async {
      // Set wide screen size
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: DocumentManagerScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Verify menu button is not present
      expect(find.byIcon(Icons.menu), findsNothing);
      // Back button should be in leading position
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    });

    testWidgets('should have drawer on small screens', (tester) async {
      // Set small screen size
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: DocumentManagerScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Find the scaffold
      final scaffoldFinder = find.byType(Scaffold);
      expect(scaffoldFinder, findsOneWidget);

      // Get the scaffold widget
      final scaffold = tester.widget<Scaffold>(scaffoldFinder);

      // Verify drawer is present
      expect(scaffold.drawer, isNotNull);
    });

    testWidgets('should not have drawer on wide screens', (tester) async {
      // Set wide screen size
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: DocumentManagerScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Find the scaffold
      final scaffoldFinder = find.byType(Scaffold);
      expect(scaffoldFinder, findsOneWidget);

      // Get the scaffold widget
      final scaffold = tester.widget<Scaffold>(scaffoldFinder);

      // Verify drawer is null on wide screens
      expect(scaffold.drawer, isNull);
    });

    testWidgets('should open drawer when menu button is tapped', (tester) async {
      // Set small screen size
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: DocumentManagerScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Verify drawer is not visible initially
      expect(find.byType(Drawer), findsNothing);

      // Tap menu button
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      // Verify drawer is now visible
      expect(find.byType(Drawer), findsOneWidget);
      expect(find.byType(TreeNavigationWidget), findsNWidgets(1));
    });

    testWidgets('drawer should contain TreeNavigationWidget', (tester) async {
      // Set small screen size
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: DocumentManagerScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Open drawer
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      // Verify TreeNavigationWidget is in the drawer
      final drawerFinder = find.byType(Drawer);
      expect(drawerFinder, findsOneWidget);

      // Find TreeNavigationWidget inside drawer
      final treeNavFinder = find.descendant(
        of: drawerFinder,
        matching: find.byType(TreeNavigationWidget),
      );
      expect(treeNavFinder, findsOneWidget);
    });

    testWidgets('drawer width should be min(screen width * 0.85, 300)', (tester) async {
      // Test with small screen (400px width)
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: DocumentManagerScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Find the scaffold
      final scaffoldFinder = find.byType(Scaffold);
      final scaffold = tester.widget<Scaffold>(scaffoldFinder);

      // Get drawer widget
      final drawer = scaffold.drawer as Drawer;

      // Expected width: min(400 * 0.85, 300) = min(340, 300) = 300
      expect(drawer.width, equals(300));
    });

    testWidgets('drawer width should respect 85% limit on very small screens', (tester) async {
      // Test with very small screen (300px width)
      tester.view.physicalSize = const Size(300, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: DocumentManagerScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Find the scaffold
      final scaffoldFinder = find.byType(Scaffold);
      final scaffold = tester.widget<Scaffold>(scaffoldFinder);

      // Get drawer widget
      final drawer = scaffold.drawer as Drawer;

      // Expected width: min(300 * 0.85, 300) = min(255, 300) = 255
      expect(drawer.width, equals(255));
    });

    testWidgets('drawer should close after entity selection', (tester) async {
      // Set small screen size
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: DocumentManagerScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Open drawer
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      // Verify drawer is open
      expect(find.byType(Drawer), findsOneWidget);

      // Find TreeNavigationWidget in drawer
      final treeNavFinder = find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(TreeNavigationWidget),
      );
      expect(treeNavFinder, findsOneWidget);

      // Get the TreeNavigationWidget
      final treeNavWidget = tester.widget<TreeNavigationWidget>(treeNavFinder);
      
      // Verify onEntitySelected callback is set
      expect(treeNavWidget.onEntitySelected, isNotNull);

      // Simulate entity selection by calling the callback directly
      // (In a real scenario, this would be triggered by tapping an entity folder)
      treeNavWidget.onEntitySelected!();
      await tester.pumpAndSettle();

      // Verify drawer is closed
      expect(find.byType(Drawer), findsNothing);
    });
  });
}
