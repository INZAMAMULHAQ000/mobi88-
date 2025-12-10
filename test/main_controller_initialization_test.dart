import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/repositories/data_repository.dart';
import 'package:apartment_mgmt/my_guests_screen.dart';
import 'package:apartment_mgmt/models/guest.dart';

void main() {
  group('Main.dart Controller Initialization - Requirements 3.1, 3.2', () {
    test('Requirement 3.1: MyGuestsController provides cached data immediately upon creation', () async {
      // Simulate the initialization sequence from main.dart
      final dataRepo = DataRepository();
      
      // Initialize DataRepository (this happens in main() before runApp())
      await dataRepo.initialize();
      
      // Create MyGuestsController (this happens in ManagementDashboard.initState())
      final controller = MyGuestsController();
      
      // Requirement 3.1: WHEN the MyGuestsController is created 
      // THEN the system SHALL immediately provide any cached guest data to the UI
      
      // Verify controller has immediate access to cached data
      // Even if the cache is empty, it should be accessible without waiting
      expect(controller.guests, isA<List<Guest>>());
      
      // The guests list should be the same as what's in the repository cache
      expect(controller.guests.length, equals(dataRepo.guests.length));
      
      controller.dispose();
    });
    
    test('Requirement 3.2: MyGuestsController initialization is synchronous', () {
      // Requirement 3.2: WHEN cached data is available 
      // THEN the system SHALL display it without showing a loading indicator
      
      // This test verifies that controller creation is synchronous
      // and doesn't require awaiting any futures
      
      final controller = MyGuestsController();
      
      // Should be able to access guests immediately (synchronously)
      final guests = controller.guests;
      expect(guests, isA<List<Guest>>());
      
      // No async operations needed - data is available immediately
      
      controller.dispose();
    });
    
    test('Controller is created after DataRepository.initialize() in main.dart', () async {
      // This test verifies the initialization order:
      // 1. DataRepository.initialize() is called in main()
      // 2. Controllers are created in ManagementDashboard.initState()
      
      final dataRepo = DataRepository();
      
      // Step 1: Initialize repository (happens in main())
      await dataRepo.initialize();
      
      // Step 2: Create controller (happens in initState())
      final controller = MyGuestsController();
      
      // Verify the controller has access to the initialized repository's cache
      expect(controller.guests, isA<List<Guest>>());
      expect(controller.guests.length, equals(dataRepo.guests.length));
      
      controller.dispose();
    });
  });
}
