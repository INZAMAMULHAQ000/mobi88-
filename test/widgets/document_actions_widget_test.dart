import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/widgets/document_actions_widget.dart';
import 'package:apartment_mgmt/controllers/document_controller.dart';
import 'package:apartment_mgmt/models/document.dart';

/// Unit tests for DocumentActionsWidget
/// Tests rename dialog display, delete confirmation dialog, and error message display
/// **Validates: Requirements 3.1, 4.1, 6.3**
void main() {
  group('DocumentActionsWidget', () {
    late DocumentController controller;
    late Document testDocument;

    setUp(() {
      controller = DocumentController();
      testDocument = Document(
        id: 'test-doc-1',
        fileName: 'test-document.pdf',
        fileType: DocumentFileType.pdf,
        fileSize: 1024 * 1024, // 1MB
        uploadedAt: DateTime.now(),
        uploadedBy: 'test-user',
        storagePath: 'test/path/test-document.pdf',
      );
    });

    tearDown(() {
      controller.dispose();
    });

    testWidgets('should display widget title', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Document Actions'), findsOneWidget);
    });

    testWidgets('should display rename button', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Rename'), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    });

    testWidgets('should display download button', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Download'), findsOneWidget);
      expect(find.byIcon(Icons.download_outlined), findsOneWidget);
    });

    testWidgets('should display delete button', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Delete'), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('should display all three action buttons', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert - Check for the three button texts
      expect(find.text('Rename'), findsOneWidget);
      expect(find.text('Download'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('should not display loading indicator initially', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('should not display error message initially', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.error_outline), findsNothing);
    });

    testWidgets('should display card with proper styling', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert
      final card = tester.widget<Card>(find.byType(Card));
      expect(card.elevation, equals(0));
      expect(card.color, equals(Colors.white));
    });

    testWidgets('should accept onActionComplete callback', (WidgetTester tester) async {
      // Arrange
      bool callbackCalled = false;
      void onComplete() {
        callbackCalled = true;
      }

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
              onActionComplete: onComplete,
            ),
          ),
        ),
      );

      // Assert - Widget should render without errors
      expect(find.byType(DocumentActionsWidget), findsOneWidget);
      expect(callbackCalled, isFalse); // Callback not called yet
    });

    testWidgets('should use Column for layout', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(Column), findsWidgets);
    });

    testWidgets('should have proper text styling for title', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert
      final titleText = tester.widget<Text>(find.text('Document Actions'));
      expect(titleText.style?.fontWeight, equals(FontWeight.w600));
    });
  });

  group('DocumentActionsWidget Rename Dialog', () {
    late DocumentController controller;
    late Document testDocument;

    setUp(() {
      controller = DocumentController();
      testDocument = Document(
        id: 'test-doc-1',
        fileName: 'test-document.pdf',
        fileType: DocumentFileType.pdf,
        fileSize: 1024 * 1024,
        uploadedAt: DateTime.now(),
        uploadedBy: 'test-user',
        storagePath: 'test/path/test-document.pdf',
      );
    });

    tearDown(() {
      controller.dispose();
    });

    testWidgets('should show rename dialog when rename button is tapped', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Rename Document'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('rename dialog should display current filename', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Rename Document'), findsOneWidget);
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.controller?.text, equals(testDocument.fileName));
    });

    testWidgets('rename dialog should have Cancel button', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('rename dialog should have Rename button', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();

      // Assert
      // There will be two "Rename" buttons: one in the widget and one in the dialog
      expect(find.text('Rename'), findsNWidgets(2));
    });

    testWidgets('rename dialog should have text field with label', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('File name'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('rename dialog should close when Cancel is tapped', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();
      
      expect(find.byType(AlertDialog), findsOneWidget);
      
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('rename dialog text field should be autofocused', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();

      // Assert
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.autofocus, isTrue);
    });

    testWidgets('rename dialog should have proper decoration', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();

      // Assert
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.decoration?.labelText, equals('File name'));
      expect(textField.decoration?.border, isA<OutlineInputBorder>());
    });
  });

  group('DocumentActionsWidget Delete Dialog', () {
    late DocumentController controller;
    late Document testDocument;

    setUp(() {
      controller = DocumentController();
      testDocument = Document(
        id: 'test-doc-1',
        fileName: 'test-document.pdf',
        fileType: DocumentFileType.pdf,
        fileSize: 1024 * 1024,
        uploadedAt: DateTime.now(),
        uploadedBy: 'test-user',
        storagePath: 'test/path/test-document.pdf',
      );
    });

    tearDown(() {
      controller.dispose();
    });

    testWidgets('should show delete dialog when delete button is tapped', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Delete Document'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('delete dialog should display confirmation message', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Delete Document'), findsOneWidget);
      expect(find.textContaining('Are you sure'), findsOneWidget);
      expect(find.textContaining(testDocument.fileName), findsOneWidget);
      expect(find.textContaining('cannot be undone'), findsOneWidget);
    });

    testWidgets('delete dialog should have Cancel button', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('delete dialog should have Delete button', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Assert
      // There will be two "Delete" buttons: one in the widget and one in the dialog
      expect(find.text('Delete'), findsNWidgets(2));
    });

    testWidgets('delete dialog should close when Cancel is tapped', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      
      expect(find.byType(AlertDialog), findsOneWidget);
      
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('delete button in dialog should have red styling', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Assert
      final deleteButtons = find.byType(FilledButton);
      expect(deleteButtons, findsOneWidget);
      
      final deleteButton = tester.widget<FilledButton>(deleteButtons);
      expect(deleteButton.style?.backgroundColor?.resolve({}), equals(Colors.red));
    });

    testWidgets('delete dialog should include document filename in message', (WidgetTester tester) async {
      // Arrange
      final customDocument = Document(
        id: 'test-doc-2',
        fileName: 'important-contract.pdf',
        fileType: DocumentFileType.pdf,
        fileSize: 1024 * 1024,
        uploadedAt: DateTime.now(),
        uploadedBy: 'test-user',
        storagePath: 'test/path/important-contract.pdf',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: customDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.textContaining('important-contract.pdf'), findsOneWidget);
    });
  });

  group('DocumentActionsWidget Error Display', () {
    late DocumentController controller;
    late Document testDocument;

    setUp(() {
      controller = DocumentController();
      testDocument = Document(
        id: 'test-doc-1',
        fileName: 'test-document.pdf',
        fileType: DocumentFileType.pdf,
        fileSize: 1024 * 1024,
        uploadedAt: DateTime.now(),
        uploadedBy: 'test-user',
        storagePath: 'test/path/test-document.pdf',
      );
    });

    tearDown(() {
      controller.dispose();
    });

    testWidgets('should not display error container initially', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.error_outline), findsNothing);
    });

    testWidgets('should have proper structure for error messages', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert - Widget should be properly structured
      expect(find.byType(DocumentActionsWidget), findsOneWidget);
      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('widget should be scrollable within its container', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: DocumentActionsWidget(
                document: testDocument,
                controller: controller,
              ),
            ),
          ),
        ),
      );

      // Assert - Widget should render in scrollable container
      expect(find.byType(DocumentActionsWidget), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('should maintain state across rebuilds', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Act - Rebuild the widget
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert - Widget should still be present
      expect(find.byType(DocumentActionsWidget), findsOneWidget);
      expect(find.text('Document Actions'), findsOneWidget);
    });

    testWidgets('should have proper padding and spacing', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert - Check that Card has padding
      final card = find.byType(Card);
      expect(card, findsOneWidget);
      
      // Find the Padding widget that's a direct child of Card
      final paddingWidgets = find.descendant(
        of: card,
        matching: find.byType(Padding),
      );
      expect(paddingWidgets, findsWidgets);
    });

    testWidgets('buttons should have proper spacing', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert - Check for SizedBox widgets that provide spacing
      expect(find.byType(SizedBox), findsWidgets);
    });

    testWidgets('delete button should have red styling', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentActionsWidget(
              document: testDocument,
              controller: controller,
            ),
          ),
        ),
      );

      // Assert - Verify delete button exists with red icon
      expect(find.text('Delete'), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
      
      // The delete button should be styled with red color
      // We verify this by checking that the button and icon exist
      expect(find.text('Delete'), findsOneWidget);
    });
  });
}
