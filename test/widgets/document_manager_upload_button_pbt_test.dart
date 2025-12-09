import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/document_manager_screen.dart';
import 'package:apartment_mgmt/controllers/document_controller.dart';
import 'dart:math';

// Feature: document-manager, Property 46: Upload button appears when folder selected
// **Validates: Requirements 15.1**

void main() {
  group('Document Manager - Upload Button State Property Tests', () {

    /// Property 46: Upload button appears when folder selected
    /// For any selected entity folder, an upload button should be displayed
    /// in the main content area.
    /// 
    /// This test verifies the controller behavior directly since the UI
    /// depends on the controller's selectedEntityId state.
    test(
      'Property 46: Upload button state depends on selectedEntityId - iteration test',
      () async {
        // Run multiple iterations with different entity selections
        final random = Random(42); // Fixed seed for reproducibility

        for (int iteration = 0; iteration < 100; iteration++) {
          final controller = DocumentController();
          
          try {
            // Generate random entity IDs
            final entityTypes = ['apartment', 'room', 'guest'];
            final selectedType = entityTypes[random.nextInt(entityTypes.length)];
            final selectedId = 'entity-$iteration-${random.nextInt(1000)}';

            // Initially, no entity should be selected
            expect(controller.selectedEntityId, isNull,
                reason: 'Iteration $iteration: Initially no entity should be selected');

            // Select an entity folder
            controller.selectEntityFolder(selectedType, selectedId);
            await Future.delayed(const Duration(milliseconds: 10));

            // Verify entity is selected (this is what controls upload button visibility)
            expect(controller.selectedEntityId, equals(selectedId),
                reason: 'Iteration $iteration: Entity ID should be set after selection');
            expect(controller.selectedEntityType, equals(selectedType),
                reason: 'Iteration $iteration: Entity type should be set after selection');

            // The upload button visibility is controlled by: controller.selectedEntityId != null
            // So if selectedEntityId is not null, the button should appear
            expect(controller.selectedEntityId, isNotNull,
                reason: 'Iteration $iteration: Upload button should appear when entity is selected');
          } finally {
            controller.dispose();
          }
        }
      },
    );

    test(
      'Property 46: Upload button does not appear when no folder selected',
      () async {
        final controller = DocumentController();
        
        try {
          // Initially, no entity should be selected
          expect(controller.selectedEntityId, isNull,
              reason: 'Initially no entity should be selected');

          // The upload button visibility is controlled by: controller.selectedEntityId != null
          // So if selectedEntityId is null, the button should not appear
          expect(controller.selectedEntityId, isNull,
              reason: 'Upload button should not appear when no folder is selected');
        } finally {
          controller.dispose();
        }
      },
    );

    test(
      'Property 46: Upload button appears for all entity types',
      () async {
        final entityTypes = ['apartment', 'room', 'guest'];

        for (final entityType in entityTypes) {
          final controller = DocumentController();
          
          try {
            // Select an entity folder
            controller.selectEntityFolder(entityType, 'test-id-$entityType');
            await Future.delayed(const Duration(milliseconds: 10));

            // Verify entity is selected
            expect(controller.selectedEntityId, equals('test-id-$entityType'),
                reason: 'Entity ID should be set for $entityType');
            expect(controller.selectedEntityType, equals(entityType),
                reason: 'Entity type should be set for $entityType');

            // Upload button should appear (selectedEntityId != null)
            expect(controller.selectedEntityId, isNotNull,
                reason: 'Upload button should appear for $entityType');
          } finally {
            controller.dispose();
          }
        }
      },
    );

    test(
      'Property 46: Upload button persists when switching between folders',
      () async {
        final controller = DocumentController();
        
        try {
          // Select first folder
          controller.selectEntityFolder('apartment', 'apt-1');
          await Future.delayed(const Duration(milliseconds: 10));

          // Verify upload button should appear
          expect(controller.selectedEntityId, equals('apt-1'),
              reason: 'Upload button should appear for first folder');

          // Select second folder
          controller.selectEntityFolder('room', 'room-2');
          await Future.delayed(const Duration(milliseconds: 10));

          // Verify upload button should still appear
          expect(controller.selectedEntityId, equals('room-2'),
              reason: 'Upload button should appear for second folder');

          // Select third folder
          controller.selectEntityFolder('guest', 'guest-3');
          await Future.delayed(const Duration(milliseconds: 10));

          // Verify upload button should still appear
          expect(controller.selectedEntityId, equals('guest-3'),
              reason: 'Upload button should appear for third folder');
        } finally {
          controller.dispose();
        }
      },
    );

    test(
      'Property 46: Upload button state is consistent across notifications',
      () async {
        final controller = DocumentController();
        
        try {
          // Select an entity folder
          controller.selectEntityFolder('apartment', 'apt-123');
          await Future.delayed(const Duration(milliseconds: 10));

          // Verify upload button should appear
          expect(controller.selectedEntityId, equals('apt-123'),
              reason: 'Upload button should appear initially');

          // Trigger a notification
          controller.notifyListeners();
          await Future.delayed(const Duration(milliseconds: 10));

          // Verify upload button should still appear
          expect(controller.selectedEntityId, equals('apt-123'),
              reason: 'Upload button should persist after notification');

          // Trigger another notification
          controller.notifyListeners();
          await Future.delayed(const Duration(milliseconds: 10));

          // Verify upload button should still appear
          expect(controller.selectedEntityId, equals('apt-123'),
              reason: 'Upload button should persist after multiple notifications');
        } finally {
          controller.dispose();
        }
      },
    );

    test(
      'Property 46: Upload button appears immediately when folder is selected',
      () async {
        final controller = DocumentController();
        
        try {
          // Verify upload button should not appear initially
          expect(controller.selectedEntityId, isNull,
              reason: 'Upload button should not appear initially');

          // Select an entity folder
          controller.selectEntityFolder('apartment', 'apt-123');

          // Verify upload button should appear immediately (no delay)
          expect(controller.selectedEntityId, equals('apt-123'),
              reason: 'Upload button should appear immediately after folder selection');
        } finally {
          controller.dispose();
        }
      },
    );

    test(
      'Property 46: All entity types support upload button',
      () async {
        final entityTypes = ['apartment', 'room', 'guest'];
        final random = Random(456);

        for (int iteration = 0; iteration < 50; iteration++) {
          final controller = DocumentController();
          
          try {
            final selectedType = entityTypes[random.nextInt(entityTypes.length)];
            final selectedId = 'entity-$iteration-${random.nextInt(1000)}';

            // Select an entity folder
            controller.selectEntityFolder(selectedType, selectedId);

            // Verify upload button should appear for any entity type
            expect(controller.selectedEntityId, equals(selectedId),
                reason: 'Iteration $iteration: Upload button should appear for $selectedType');
            expect(controller.selectedEntityType, equals(selectedType),
                reason: 'Iteration $iteration: Entity type should be $selectedType');
          } finally {
            controller.dispose();
          }
        }
      },
    );
  });
}
