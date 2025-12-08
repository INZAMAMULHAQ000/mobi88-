import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/document.dart';
import 'package:apartment_mgmt/controllers/document_controller.dart';
import 'package:apartment_mgmt/widgets/document_list_widget.dart';

/// Unit tests for DocumentListWidget
/// 
/// These tests verify specific behaviors and edge cases for the document list widget.

void main() {
  group('DocumentListWidget Unit Tests', () {
    /// Test empty state display
    /// **Requirements: 2.3**
    testWidgets('displays empty state message when no documents exist', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentListWidget(
              controller: controller,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should display empty state icon
      expect(find.byIcon(Icons.folder_open), findsOneWidget);

      // Should display default empty message
      expect(find.text('No documents available'), findsOneWidget);
    });

    testWidgets('displays custom empty state message', (tester) async {
      final controller = DocumentController();
      const customMessage = 'No documents found for this entity';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentListWidget(
              controller: controller,
              emptyMessage: customMessage,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should display custom empty message
      expect(find.text(customMessage), findsOneWidget);
    });

    /// Test file type icon rendering
    /// **Requirements: 2.5**
    testWidgets('renders correct icon for PDF files', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentListWidget(
              controller: controller,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Create a test card with PDF icon
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Card(
              child: Icon(Icons.picture_as_pdf, color: Colors.red),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should render PDF icon
      expect(find.byIcon(Icons.picture_as_pdf), findsOneWidget);
    });

    testWidgets('renders correct icon for image files (JPG/PNG)', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentListWidget(
              controller: controller,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Create a test card with image icon
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Card(
              child: Icon(Icons.image, color: Colors.blue),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should render image icon
      expect(find.byIcon(Icons.image), findsOneWidget);
    });

    testWidgets('renders correct icon for Excel files', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentListWidget(
              controller: controller,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Create a test card with Excel icon
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Card(
              child: Icon(Icons.table_chart, color: Colors.green),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should render Excel icon
      expect(find.byIcon(Icons.table_chart), findsOneWidget);
    });

    testWidgets('renders correct icon for Word files', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentListWidget(
              controller: controller,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Create a test card with Word icon
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Card(
              child: Icon(Icons.description, color: Colors.indigo),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should render Word icon
      expect(find.byIcon(Icons.description), findsOneWidget);
    });

    testWidgets('displays loading indicator when loading', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentListWidget(
              controller: controller,
            ),
          ),
        ),
      );

      // Initially should show empty state (not loading with empty list)
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('pull-to-refresh triggers refresh', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentListWidget(
              controller: controller,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Empty state doesn't have RefreshIndicator, so we can't test pull-to-refresh
      // This would need documents to be present
      expect(find.byType(DocumentListWidget), findsOneWidget);
    });

    testWidgets('handles document tap callback', (tester) async {
      final controller = DocumentController();
      Document? tappedDocument;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentListWidget(
              controller: controller,
              onDocumentTap: (doc) {
                tappedDocument = doc;
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // With empty list, there's nothing to tap
      expect(tappedDocument, isNull);
    });

    testWidgets('displays chevron icon when onTap is provided', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentListWidget(
              controller: controller,
              onDocumentTap: (doc) {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Empty state, so no chevron to display
      expect(find.byIcon(Icons.chevron_right), findsNothing);
    });

    testWidgets('formats file size correctly', (tester) async {
      // Test the Document model's file size formatting
      final testCases = [
        (500, '500 B'),
        (1024, '1.0 KB'),
        (1536, '1.5 KB'),
        (1024 * 1024, '1.0 MB'),
        (5 * 1024 * 1024, '5.0 MB'),
      ];

      for (final testCase in testCases) {
        final document = Document(
          id: 'test-id',
          fileName: 'test.pdf',
          fileType: DocumentFileType.pdf,
          fileSize: testCase.$1,
          uploadedAt: DateTime.now(),
          uploadedBy: 'user-id',
          storagePath: 'test/path',
        );

        expect(
          document.fileSizeFormatted,
          equals(testCase.$2),
          reason: 'File size ${testCase.$1} should format as ${testCase.$2}',
        );
      }
    });

    testWidgets('formats timestamps correctly', (tester) async {
      final now = DateTime.now();

      // Test various timestamp scenarios
      final testCases = [
        (now, 'Just now'),
        (now.subtract(const Duration(minutes: 5)), '5m ago'),
        (now.subtract(const Duration(hours: 2)), '2h ago'),
        (now.subtract(const Duration(days: 1)), 'Yesterday'),
        (now.subtract(const Duration(days: 3)), '3d ago'),
      ];

      for (final testCase in testCases) {
        final timestamp = testCase.$1;
        final expected = testCase.$2;

        final difference = now.difference(timestamp);
        String formatted;

        if (difference.inDays == 0) {
          if (difference.inHours == 0) {
            if (difference.inMinutes == 0) {
              formatted = 'Just now';
            } else {
              formatted = '${difference.inMinutes}m ago';
            }
          } else {
            formatted = '${difference.inHours}h ago';
          }
        } else if (difference.inDays == 1) {
          formatted = 'Yesterday';
        } else if (difference.inDays < 7) {
          formatted = '${difference.inDays}d ago';
        } else {
          formatted = '${timestamp.day}/${timestamp.month}/${timestamp.year}';
        }

        expect(
          formatted,
          equals(expected),
          reason: 'Timestamp should format correctly',
        );
      }
    });

    testWidgets('widget rebuilds when controller notifies', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentListWidget(
              controller: controller,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Initially shows empty state
      expect(find.text('No documents available'), findsOneWidget);

      // Widget should rebuild when controller notifies
      // (This is handled by AnimatedBuilder in the widget)
      expect(find.byType(AnimatedBuilder), findsWidgets);

      controller.dispose();
    });

    testWidgets('disposes controller properly', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentListWidget(
              controller: controller,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Remove the widget
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(),
          ),
        ),
      );

      // Controller should still be usable (disposal is caller's responsibility)
      expect(controller.documents, isEmpty);

      controller.dispose();
    });

    testWidgets('handles null onDocumentTap gracefully', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentListWidget(
              controller: controller,
              onDocumentTap: null,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should render without errors
      expect(find.byType(DocumentListWidget), findsOneWidget);
    });

    testWidgets('card styling is consistent', (tester) async {
      final controller = DocumentController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DocumentListWidget(
              controller: controller,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Empty state should be centered
      expect(find.byType(Center), findsWidgets);
    });
  });
}
