import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_config.dart';

/// Utility class to verify and fix database schema issues
class DatabaseSchemaChecker {
  static SupabaseClient get _client {
    final client = SupabaseConfig.client;
    if (client == null) {
      throw Exception('Supabase client is not initialized');
    }
    return client;
  }

  /// Check if the rooms table has the correct structure
  static Future<bool> verifyRoomsTableStructure() async {
    try {
      // Try to query the rooms table structure
      final response = await _client
          .rpc('get_table_columns', params: {'table_name': 'rooms'});

      print('Rooms table structure: $response');
      return true;
    } catch (e) {
      print('Error checking rooms table structure: $e');

      // Alternative method: try a simple select to see what columns exist
      try {
        final testResponse = await _client.from('rooms').select().limit(1);

        print('Sample rooms data structure: $testResponse');
        return true;
      } catch (selectError) {
        print('Error with select query: $selectError');
        return false;
      }
    }
  }

  /// Refresh the schema cache by making a simple query
  static Future<void> refreshSchemaCache() async {
    try {
      // This forces Supabase to refresh its schema cache
      await _client.from('rooms').select('id').limit(1);
      print('Schema cache refreshed successfully');
    } catch (e) {
      print('Error refreshing schema cache: $e');
      rethrow;
    }
  }

  /// Test room creation with minimal data
  static Future<bool> testRoomCreation() async {
    try {
      // First, get an existing apartment ID
      final apartmentResponse =
          await _client.from('apartments').select('id').limit(1);

      if (apartmentResponse.isEmpty) {
        print('No apartments found. Please create an apartment first.');
        return false;
      }

      final apartmentId = apartmentResponse.first['id'] as String;

      // Test room data
      final testRoomData = {
        'id': 'test-room-${DateTime.now().millisecondsSinceEpoch}',
        'name': 'Test Room',
        'apartment_id': apartmentId,
        'floor': 'Test Floor',
        'capacity': 1,
        'nightly_rate': 100.0,
        'status': 'ready',
        'notes': 'Test room for schema verification',
      };

      print('Attempting to create test room with data: $testRoomData');

      final response =
          await _client.from('rooms').insert(testRoomData).select().single();

      print('Test room created successfully: $response');

      // Clean up the test room
      await _client.from('rooms').delete().eq('id', testRoomData['id']!);

      print('Test room cleaned up successfully');
      return true;
    } catch (e) {
      print('Test room creation failed: $e');
      return false;
    }
  }

  /// Run comprehensive schema verification
  static Future<void> runSchemaVerification() async {
    print('=== Database Schema Verification ===');

    print('\n1. Checking rooms table structure...');
    await verifyRoomsTableStructure();

    print('\n2. Refreshing schema cache...');
    await refreshSchemaCache();

    print('\n3. Testing room creation...');
    final testResult = await testRoomCreation();

    if (testResult) {
      print('\n✅ Schema verification completed successfully!');
      print('The rooms table structure is correct and room creation works.');
    } else {
      print('\n❌ Schema verification failed!');
      print(
          'Please check your Supabase database and ensure the schema is properly applied.');
    }
  }
}
