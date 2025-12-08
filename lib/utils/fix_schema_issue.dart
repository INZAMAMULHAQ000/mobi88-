import 'package:flutter/material.dart';
import '../supabase_config.dart';
import 'database_schema_checker.dart';

/// Widget to help diagnose and fix the schema issue
class FixSchemaIssueScreen extends StatefulWidget {
  const FixSchemaIssueScreen({super.key});

  @override
  State<FixSchemaIssueScreen> createState() => _FixSchemaIssueScreenState();
}

class _FixSchemaIssueScreenState extends State<FixSchemaIssueScreen> {
  String _output = '';
  bool _isLoading = false;

  void _addOutput(String message) {
    setState(() {
      _output += '$message\n';
    });
  }

  Future<void> _runSchemaCheck() async {
    setState(() {
      _isLoading = true;
      _output = '';
    });

    try {
      _addOutput('Starting schema verification...');
      await DatabaseSchemaChecker.runSchemaVerification();
    } catch (e) {
      _addOutput('Error during schema verification: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testDirectRoomCreation() async {
    setState(() {
      _isLoading = true;
      _output = '';
    });

    try {
      _addOutput('Testing direct room creation...');

      final client = SupabaseConfig.client;
      if (client == null) {
        _addOutput('❌ Supabase client is not initialized');
        return;
      }

      // Get first apartment
      final apartmentResponse =
          await client.from('apartments').select('id, name').limit(1);

      if (apartmentResponse.isEmpty) {
        _addOutput('❌ No apartments found. Create an apartment first.');
        return;
      }

      final apartment = apartmentResponse.first;
      _addOutput(
          '✅ Found apartment: ${apartment['name']} (${apartment['id']})');

      // Try to create a room directly
      final roomData = {
        'id': 'fix-test-${DateTime.now().millisecondsSinceEpoch}',
        'name': 'Fix Test Room',
        'apartment_id': apartment['id'],
        'floor': '1st Floor',
        'capacity': 2,
        'nightly_rate': 50000.0,
        'status': 'ready',
        'notes': 'Test room to verify schema fix',
      };

      _addOutput('Attempting to insert room data...');
      _addOutput('Room data: $roomData');

      final response =
          await client.from('rooms').insert(roomData).select().single();

      _addOutput('✅ Room created successfully!');
      _addOutput('Response: $response');

      // Clean up
      await client.from('rooms').delete().eq('id', roomData['id']!);

      _addOutput('✅ Test room cleaned up');
      _addOutput(
          '\n🎉 Schema issue is FIXED! You can now create rooms normally.');
    } catch (e) {
      _addOutput('❌ Room creation failed: $e');
      _addOutput('\n💡 Possible solutions:');
      _addOutput('1. Run the SQL schema in your Supabase SQL Editor');
      _addOutput('2. Check if the rooms table exists');
      _addOutput('3. Verify the apartment_id column exists');
      _addOutput('4. Restart your Supabase project if needed');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fix Schema Issue'),
        backgroundColor: Colors.red.shade100,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.error, color: Colors.red.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'Schema Issue Detected',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'The apartment_id column is missing from the rooms table schema cache. '
                      'This usually means the database schema was not properly applied.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _runSchemaCheck,
                    icon: const Icon(Icons.search),
                    label: const Text('Check Schema'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _testDirectRoomCreation,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Test Fix'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),
            if (_output.isNotEmpty)
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SingleChildScrollView(
                      child: Text(
                        _output,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
