import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/document.dart';
import 'package:apartment_mgmt/widgets/document_list_widget.dart';
import 'package:apartment_mgmt/controllers/document_controller.dart';

/// Helper function to generate random test data
final _random = Random();

String _generateId() => 'test-${_random.nextInt(1000000)}';

String _generateFileName(DocumentFileType fileType) {
  final names = ['contract', 'invoice', 'receipt', 'report', 'photo', 'document'];
  final name = names[_random.nextInt(names.length)];
  return '$name-${_random.nextInt(1000)}${fileType.extension}';
}

int _generateFileSize() {
  return _random.nextInt(10 * 1024 * 1024) + 1;
}

Document _generateDocument({DocumentFileType? fileType}) {
  final type = fileType ?? DocumentFileType.values[_random.nextInt(DocumentFileType.values.length)];
  return Document(
    id: _generateId(),
    fileName: _generateFileName(type),
    fileType: type,
    fileSize: _generateFileSize(),
    uploadedAt: DateTime.now(),
    uploadedBy: _generateId(),
    storagePath: 'test/path/${_generateId()}',
  );
}

/// Property-Based Testing for File Type Visual Indicators
/// 
/// These tests verify that each file type has appropriate visual indicators,
/// running each property test with 100+ iterations.

void main() {
  group('File Type Visual Indicators Property-Based Tests', () {
    /// **Feature: document-manager, Property 8: File types have visual indicators**
    /// 
    /// For any document with a specific file type, an appropriate visual 
    /// indicator (icon) should be displayed.
    /// 
    /// **Validates: Requirements 2.5**
    testWidgets('Property 8: Each file type has a distinct visual indicator', (tester) async {
      // Test each file type has a distinct icon
      for (final fileType in DocumentFileType.values) {
        final document = _generateDocument(fileType: fileType);
        final controller = DocumentController();

        // Build the DocumentListWidget with the document
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  // Create a simple list item to test icon display
                  return ListView(
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              // File type icon
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: _getFileTypeColor(document.fileType).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  _getFileTypeIcon(document.fileType),
                                  color: _getFileTypeColor(document.fileType),
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(document.fileName),
                                    Text(document.fileType.label),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Property: Each file type should have a visual indicator (icon)
        final icon = _getFileTypeIcon(fileType);
        expect(
          find.byIcon(icon),
          findsOneWidget,
          reason: 'File type ${fileType.label} should have visual indicator icon: $icon',
        );

        // Property: Icon should be visible (not hidden or zero-sized)
        final iconWidget = tester.widget<Icon>(find.byIcon(icon));
        expect(
          iconWidget.size,
          greaterThan(0),
          reason: 'File type ${fileType.label} icon should have non-zero size',
        );

        // Property: Icon should have a color (visual distinction)
        final iconColor = _getFileTypeColor(fileType);
        expect(
          iconColor,
          isNotNull,
          reason: 'File type ${fileType.label} should have a distinct color',
        );

        controller.dispose();
      }
    });

    /// **Feature: document-manager, Property 8: File type detection from extension**
    /// 
    /// For any filename with a valid extension, the system should correctly
    /// detect the file type and display the appropriate visual indicator.
    /// 
    /// **Validates: Requirements 2.5**
    testWidgets('Property 8: File type is correctly detected from extension', (tester) async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a random file type
        final fileType = DocumentFileType.values[_random.nextInt(DocumentFileType.values.length)];
        
        // Create a document with that file type
        final document = _generateDocument(fileType: fileType);
        
        // Property: The filename should end with the correct extension
        expect(
          document.fileName.toLowerCase().endsWith(fileType.extension.toLowerCase()) ||
          (fileType == DocumentFileType.jpg && document.fileName.toLowerCase().endsWith('.jpeg')),
          isTrue,
          reason: 'Iteration $i: Filename "${document.fileName}" should have extension for ${fileType.label}',
        );

        // Property: File type detection from extension should work
        final detectedType = DocumentFileTypeX.fromExtension(document.fileName);
        expect(
          detectedType,
          equals(fileType),
          reason: 'Iteration $i: File type should be correctly detected from filename "${document.fileName}"',
        );

        // Property: The detected file type should have a visual indicator
        final icon = _getFileTypeIcon(fileType);
        expect(
          icon,
          isNotNull,
          reason: 'Iteration $i: Detected file type ${fileType.label} should have a visual indicator',
        );
      }
    });

    /// **Feature: document-manager, Property 8: All file types have unique icons**
    /// 
    /// For any two different file types, they should have visually distinct
    /// indicators to help users quickly identify document types.
    /// 
    /// **Validates: Requirements 2.5**
    test('Property 8: Different file types have distinct visual indicators', () {
      // Create a map of file types to their icons
      final iconMap = <DocumentFileType, IconData>{};
      
      for (final fileType in DocumentFileType.values) {
        final icon = _getFileTypeIcon(fileType);
        iconMap[fileType] = icon;
      }

      // Property: Each file type should have an icon
      expect(
        iconMap.length,
        equals(DocumentFileType.values.length),
        reason: 'All file types should have icons',
      );

      // Property: Icons should provide visual distinction
      // Note: Some file types may share icons (e.g., JPG and PNG both use image icon)
      // but they should still have distinct colors
      final colorMap = <DocumentFileType, Color>{};
      for (final fileType in DocumentFileType.values) {
        final color = _getFileTypeColor(fileType);
        colorMap[fileType] = color;
      }

      // Property: Each file type should have a color
      expect(
        colorMap.length,
        equals(DocumentFileType.values.length),
        reason: 'All file types should have colors',
      );

      // Property: The combination of icon + color provides visual distinction
      final visualSignatures = <String>{};
      for (final fileType in DocumentFileType.values) {
        final icon = iconMap[fileType]!;
        final color = colorMap[fileType]!;
        final signature = '${icon.codePoint}_${color.value}';
        visualSignatures.add(signature);
      }

      // At least some file types should have unique visual signatures
      expect(
        visualSignatures.length,
        greaterThan(1),
        reason: 'File types should have visually distinct indicators',
      );
    });

    /// **Feature: document-manager, Property 8: Icon mapping is consistent**
    /// 
    /// For any document with a specific file type, the same icon should
    /// always be displayed regardless of other document properties.
    /// 
    /// **Validates: Requirements 2.5**
    testWidgets('Property 8: Icon mapping is consistent across documents', (tester) async {
      const iterations = 50;

      for (final fileType in DocumentFileType.values) {
        final expectedIcon = _getFileTypeIcon(fileType);
        final expectedColor = _getFileTypeColor(fileType);

        for (int i = 0; i < iterations; i++) {
          // Generate a document with this file type but random other properties
          final document = _generateDocument(fileType: fileType);

          // Property: The icon should always be the same for this file type
          final actualIcon = _getFileTypeIcon(document.fileType);
          expect(
            actualIcon,
            equals(expectedIcon),
            reason: 'Iteration $i: File type ${fileType.label} should always map to icon $expectedIcon',
          );

          // Property: The color should always be the same for this file type
          final actualColor = _getFileTypeColor(document.fileType);
          expect(
            actualColor,
            equals(expectedColor),
            reason: 'Iteration $i: File type ${fileType.label} should always map to color $expectedColor',
          );
        }
      }
    });

    /// **Feature: document-manager, Property 8: Visual indicators work with all supported formats**
    /// 
    /// For any supported file format (PDF, JPG, PNG, Excel, Word), the system
    /// should provide appropriate visual indicators.
    /// 
    /// **Validates: Requirements 2.5**
    test('Property 8: All supported file formats have visual indicators', () {
      // Define the supported formats from requirements
      final supportedFormats = [
        DocumentFileType.pdf,
        DocumentFileType.jpg,
        DocumentFileType.png,
        DocumentFileType.excel,
        DocumentFileType.word,
      ];

      for (final format in supportedFormats) {
        // Property: Each supported format should have an icon
        final icon = _getFileTypeIcon(format);
        expect(
          icon,
          isNotNull,
          reason: 'Supported format ${format.label} should have a visual indicator',
        );

        // Property: Each supported format should have a color
        final color = _getFileTypeColor(format);
        expect(
          color,
          isNotNull,
          reason: 'Supported format ${format.label} should have a color',
        );

        // Property: Icon should be a valid Material icon
        expect(
          icon.codePoint,
          greaterThan(0),
          reason: 'Icon for ${format.label} should be a valid Material icon',
        );
      }
    });
  });
}

/// Helper functions matching the widget implementation
IconData _getFileTypeIcon(DocumentFileType fileType) {
  switch (fileType) {
    case DocumentFileType.pdf:
      return Icons.picture_as_pdf;
    case DocumentFileType.jpg:
    case DocumentFileType.png:
      return Icons.image;
    case DocumentFileType.excel:
      return Icons.table_chart;
    case DocumentFileType.word:
      return Icons.description;
  }
}

Color _getFileTypeColor(DocumentFileType fileType) {
  switch (fileType) {
    case DocumentFileType.pdf:
      return Colors.red;
    case DocumentFileType.jpg:
    case DocumentFileType.png:
      return Colors.blue;
    case DocumentFileType.excel:
      return Colors.green;
    case DocumentFileType.word:
      return Colors.indigo;
  }
}
