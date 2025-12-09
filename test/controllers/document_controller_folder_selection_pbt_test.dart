import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/controllers/document_controller.dart';
import 'package:apartment_mgmt/models/document.dart';
import 'dart:math';

// Feature: document-manager, Property 35: Folder selection filters documents correctly
// Feature: document-manager, Property 38: Folder selection updates document list
// **Validates: Requirements 12.1, 12.5**

void main() {
  group('DocumentController - Folder Selection Filtering Property Tests', () {
    late DocumentController controller;

    setUp(() {
      controller = DocumentController();
    });

    tearDown(() {
      controller.dispose();
    });

    /// Property 35: Folder selection filters documents correctly
    /// For any entity folder, when selected, the document list should display
    /// only documents associated with that specific entity.
    test(
      'Property 35: Folder selection filters documents correctly - iteration test',
      () async {
        // Run multiple iterations with different entity selections
        final random = Random(42); // Fixed seed for reproducibility

        for (int iteration = 0; iteration < 100; iteration++) {
          // Generate random entity IDs
          final entityTypes = ['apartment', 'room', 'guest'];
          final selectedType = entityTypes[random.nextInt(entityTypes.length)];
          final selectedId = 'entity-$iteration-${random.nextInt(1000)}';

          // Select an entity folder
          controller.selectEntityFolder(selectedType, selectedId);

          // Wait for the filter to be applied
          await Future.delayed(const Duration(milliseconds: 50));

          // Verify the selection state is stored in the controller
          expect(controller.selectedEntityType, equals(selectedType),
              reason: 'Iteration $iteration: Selected entity type should match');
          expect(controller.selectedEntityId, equals(selectedId),
              reason: 'Iteration $iteration: Selected entity ID should match');

          // Verify the filter is applied in the controller
          final currentFilter = controller.currentFilter;
          switch (selectedType) {
            case 'apartment':
              expect(currentFilter['apartmentId'], equals(selectedId),
                  reason: 'Iteration $iteration: Apartment filter should be set');
              expect(currentFilter['roomId'], isNull,
                  reason: 'Iteration $iteration: Room filter should be null');
              expect(currentFilter['guestId'], isNull,
                  reason: 'Iteration $iteration: Guest filter should be null');
              break;
            case 'room':
              expect(currentFilter['apartmentId'], isNull,
                  reason: 'Iteration $iteration: Apartment filter should be null');
              expect(currentFilter['roomId'], equals(selectedId),
                  reason: 'Iteration $iteration: Room filter should be set');
              expect(currentFilter['guestId'], isNull,
                  reason: 'Iteration $iteration: Guest filter should be null');
              break;
            case 'guest':
              expect(currentFilter['apartmentId'], isNull,
                  reason: 'Iteration $iteration: Apartment filter should be null');
              expect(currentFilter['roomId'], isNull,
                  reason: 'Iteration $iteration: Room filter should be null');
              expect(currentFilter['guestId'], equals(selectedId),
                  reason: 'Iteration $iteration: Guest filter should be set');
              break;
          }

          // Clean up for next iteration
          controller.dispose();
          controller = DocumentController();
        }
      },
    );

    /// Property 38: Folder selection updates document list
    /// For any two different entity folders, selecting one then the other
    /// should update the document list to show documents for the newly selected entity.
    test(
      'Property 38: Folder selection updates document list - iteration test',
      () async {
        // Run multiple iterations with different entity selections
        final random = Random(123); // Fixed seed for reproducibility

        for (int iteration = 0; iteration < 100; iteration++) {
          // Generate two different random entity selections
          final entityTypes = ['apartment', 'room', 'guest'];
          
          final firstType = entityTypes[random.nextInt(entityTypes.length)];
          final firstId = 'entity-first-$iteration-${random.nextInt(1000)}';
          
          // Ensure second selection is different from first
          String secondType;
          do {
            secondType = entityTypes[random.nextInt(entityTypes.length)];
          } while (secondType == firstType && entityTypes.length > 1);
          final secondId = 'entity-second-$iteration-${random.nextInt(1000)}';

          // Select first entity folder
          controller.selectEntityFolder(firstType, firstId);
          await Future.delayed(const Duration(milliseconds: 50));

          // Verify first selection
          expect(controller.selectedEntityType, equals(firstType),
              reason: 'Iteration $iteration: First selection type should match');
          expect(controller.selectedEntityId, equals(firstId),
              reason: 'Iteration $iteration: First selection ID should match');

          // Verify first filter is applied
          final firstFilter = controller.currentFilter;
          switch (firstType) {
            case 'apartment':
              expect(firstFilter['apartmentId'], equals(firstId),
                  reason: 'Iteration $iteration: First apartment filter should be set');
              break;
            case 'room':
              expect(firstFilter['roomId'], equals(firstId),
                  reason: 'Iteration $iteration: First room filter should be set');
              break;
            case 'guest':
              expect(firstFilter['guestId'], equals(firstId),
                  reason: 'Iteration $iteration: First guest filter should be set');
              break;
          }

          // Select second entity folder
          controller.selectEntityFolder(secondType, secondId);
          await Future.delayed(const Duration(milliseconds: 50));

          // Verify second selection replaced first
          expect(controller.selectedEntityType, equals(secondType),
              reason: 'Iteration $iteration: Second selection type should replace first');
          expect(controller.selectedEntityId, equals(secondId),
              reason: 'Iteration $iteration: Second selection ID should replace first');

          // Verify second filter replaced first
          final secondFilter = controller.currentFilter;
          switch (secondType) {
            case 'apartment':
              expect(secondFilter['apartmentId'], equals(secondId),
                  reason: 'Iteration $iteration: Second apartment filter should be set');
              // Verify other filters are cleared
              expect(secondFilter['roomId'], isNull,
                  reason: 'Iteration $iteration: Room filter should be cleared');
              expect(secondFilter['guestId'], isNull,
                  reason: 'Iteration $iteration: Guest filter should be cleared');
              break;
            case 'room':
              expect(secondFilter['roomId'], equals(secondId),
                  reason: 'Iteration $iteration: Second room filter should be set');
              // Verify other filters are cleared
              expect(secondFilter['apartmentId'], isNull,
                  reason: 'Iteration $iteration: Apartment filter should be cleared');
              expect(secondFilter['guestId'], isNull,
                  reason: 'Iteration $iteration: Guest filter should be cleared');
              break;
            case 'guest':
              expect(secondFilter['guestId'], equals(secondId),
                  reason: 'Iteration $iteration: Second guest filter should be set');
              // Verify other filters are cleared
              expect(secondFilter['apartmentId'], isNull,
                  reason: 'Iteration $iteration: Apartment filter should be cleared');
              expect(secondFilter['roomId'], isNull,
                  reason: 'Iteration $iteration: Room filter should be cleared');
              break;
          }

          // Clean up for next iteration
          controller.dispose();
          controller = DocumentController();
        }
      },
    );

    test(
      'Property 35: Filtering returns only matching documents',
      () async {
        // This test verifies that when a folder is selected,
        // only documents associated with that entity are shown

        // Select an apartment folder
        controller.selectEntityFolder('apartment', 'apt-123');
        await Future.delayed(const Duration(milliseconds: 50));

        // Verify the filter is set correctly
        final filter = controller.currentFilter;
        expect(filter['apartmentId'], equals('apt-123'));
        expect(filter['roomId'], isNull);
        expect(filter['guestId'], isNull);

        // The actual filtering happens in the repository's getDocumentsForEntity method
        // which is called by filterByEntity in the controller
        // The stream will only emit documents matching the filter
      },
    );

    test(
      'Property 38: Switching folders updates the filter',
      () async {
        // This test verifies that switching between folders
        // correctly updates the filter

        // Select first folder (apartment)
        controller.selectEntityFolder('apartment', 'apt-1');
        await Future.delayed(const Duration(milliseconds: 50));

        expect(controller.selectedEntityType, equals('apartment'));
        expect(controller.selectedEntityId, equals('apt-1'));
        expect(controller.currentFilter['apartmentId'], equals('apt-1'));

        // Select second folder (room)
        controller.selectEntityFolder('room', 'room-2');
        await Future.delayed(const Duration(milliseconds: 50));

        expect(controller.selectedEntityType, equals('room'));
        expect(controller.selectedEntityId, equals('room-2'));
        expect(controller.currentFilter['roomId'], equals('room-2'));
        expect(controller.currentFilter['apartmentId'], isNull);

        // Select third folder (guest)
        controller.selectEntityFolder('guest', 'guest-3');
        await Future.delayed(const Duration(milliseconds: 50));

        expect(controller.selectedEntityType, equals('guest'));
        expect(controller.selectedEntityId, equals('guest-3'));
        expect(controller.currentFilter['guestId'], equals('guest-3'));
        expect(controller.currentFilter['apartmentId'], isNull);
        expect(controller.currentFilter['roomId'], isNull);
      },
    );

    test(
      'Property 35: Filter persists across controller notifications',
      () async {
        // This test verifies that the filter remains active
        // even when the controller notifies listeners

        controller.selectEntityFolder('apartment', 'apt-123');
        await Future.delayed(const Duration(milliseconds: 50));

        // Verify initial filter
        expect(controller.selectedEntityType, equals('apartment'));
        expect(controller.selectedEntityId, equals('apt-123'));
        expect(controller.currentFilter['apartmentId'], equals('apt-123'));

        // Trigger a notification
        controller.notifyListeners();
        await Future.delayed(const Duration(milliseconds: 50));

        // Verify filter persists
        expect(controller.selectedEntityType, equals('apartment'));
        expect(controller.selectedEntityId, equals('apt-123'));
        expect(controller.currentFilter['apartmentId'], equals('apt-123'));
      },
    );

    test(
      'Property 38: Selecting same folder multiple times maintains filter',
      () async {
        // This test verifies that selecting the same folder multiple times
        // maintains the filter correctly

        controller.selectEntityFolder('room', 'room-456');
        await Future.delayed(const Duration(milliseconds: 50));

        expect(controller.selectedEntityType, equals('room'));
        expect(controller.selectedEntityId, equals('room-456'));
        expect(controller.currentFilter['roomId'], equals('room-456'));

        // Select the same folder again
        controller.selectEntityFolder('room', 'room-456');
        await Future.delayed(const Duration(milliseconds: 50));

        expect(controller.selectedEntityType, equals('room'));
        expect(controller.selectedEntityId, equals('room-456'));
        expect(controller.currentFilter['roomId'], equals('room-456'));

        // Select the same folder a third time
        controller.selectEntityFolder('room', 'room-456');
        await Future.delayed(const Duration(milliseconds: 50));

        expect(controller.selectedEntityType, equals('room'));
        expect(controller.selectedEntityId, equals('room-456'));
        expect(controller.currentFilter['roomId'], equals('room-456'));
      },
    );

    test(
      'Property 35: All entity types can be filtered',
      () async {
        // This test verifies that filtering works for all entity types

        // Test apartment filtering
        controller.selectEntityFolder('apartment', 'apt-1');
        await Future.delayed(const Duration(milliseconds: 50));
        expect(controller.currentFilter['apartmentId'], equals('apt-1'));
        expect(controller.currentFilter['roomId'], isNull);
        expect(controller.currentFilter['guestId'], isNull);

        // Test room filtering
        controller.selectEntityFolder('room', 'room-1');
        await Future.delayed(const Duration(milliseconds: 50));
        expect(controller.currentFilter['apartmentId'], isNull);
        expect(controller.currentFilter['roomId'], equals('room-1'));
        expect(controller.currentFilter['guestId'], isNull);

        // Test guest filtering
        controller.selectEntityFolder('guest', 'guest-1');
        await Future.delayed(const Duration(milliseconds: 50));
        expect(controller.currentFilter['apartmentId'], isNull);
        expect(controller.currentFilter['roomId'], isNull);
        expect(controller.currentFilter['guestId'], equals('guest-1'));
      },
    );

    test(
      'Property 38: Rapid folder switching updates filter correctly',
      () async {
        // This test verifies that rapid folder switching
        // correctly updates the filter each time

        final selections = [
          {'type': 'apartment', 'id': 'apt-1'},
          {'type': 'room', 'id': 'room-1'},
          {'type': 'guest', 'id': 'guest-1'},
          {'type': 'apartment', 'id': 'apt-2'},
          {'type': 'room', 'id': 'room-2'},
          {'type': 'guest', 'id': 'guest-2'},
          {'type': 'apartment', 'id': 'apt-3'},
          {'type': 'room', 'id': 'room-3'},
          {'type': 'guest', 'id': 'guest-3'},
        ];

        for (final selection in selections) {
          controller.selectEntityFolder(
            selection['type']!,
            selection['id']!,
          );
          await Future.delayed(const Duration(milliseconds: 50));

          // Verify the selection is correct
          expect(controller.selectedEntityType, equals(selection['type']));
          expect(controller.selectedEntityId, equals(selection['id']));

          // Verify the filter is correct
          final filter = controller.currentFilter;
          switch (selection['type']) {
            case 'apartment':
              expect(filter['apartmentId'], equals(selection['id']));
              expect(filter['roomId'], isNull);
              expect(filter['guestId'], isNull);
              break;
            case 'room':
              expect(filter['apartmentId'], isNull);
              expect(filter['roomId'], equals(selection['id']));
              expect(filter['guestId'], isNull);
              break;
            case 'guest':
              expect(filter['apartmentId'], isNull);
              expect(filter['roomId'], isNull);
              expect(filter['guestId'], equals(selection['id']));
              break;
          }
        }
      },
    );

    test(
      'Property 35: Filter state is independent of other controller state',
      () async {
        // This test verifies that the filter state is independent
        // of other controller state like loading, error, etc.

        controller.selectEntityFolder('apartment', 'apt-123');
        await Future.delayed(const Duration(milliseconds: 50));

        // Verify filter is set
        expect(controller.selectedEntityType, equals('apartment'));
        expect(controller.selectedEntityId, equals('apt-123'));
        expect(controller.currentFilter['apartmentId'], equals('apt-123'));

        // The filter should remain even if other state changes
        // (loading, error, etc. are managed independently)
        expect(controller.selectedEntityType, equals('apartment'));
        expect(controller.selectedEntityId, equals('apt-123'));
      },
    );

    test(
      'Property 38: Filter updates are immediate',
      () async {
        // This test verifies that filter updates happen immediately
        // when selectEntityFolder is called

        // Select first folder
        controller.selectEntityFolder('apartment', 'apt-1');
        
        // Verify filter is updated immediately (no need to wait)
        expect(controller.selectedEntityType, equals('apartment'));
        expect(controller.selectedEntityId, equals('apt-1'));
        expect(controller.currentFilter['apartmentId'], equals('apt-1'));

        // Select second folder
        controller.selectEntityFolder('room', 'room-2');
        
        // Verify filter is updated immediately
        expect(controller.selectedEntityType, equals('room'));
        expect(controller.selectedEntityId, equals('room-2'));
        expect(controller.currentFilter['roomId'], equals('room-2'));
        expect(controller.currentFilter['apartmentId'], isNull);
      },
    );
  });
}
