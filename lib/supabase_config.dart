import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase configuration and initialization
///
/// IMPORTANT: Replace these values with your actual Supabase project credentials
/// You can find these in your Supabase project settings:
/// 1. Go to https://app.supabase.com
/// 2. Select your project
/// 3. Go to Settings > API
/// 4. Copy the URL and anon/public key
class SupabaseConfig {
  // Supabase project URL
  static const String supabaseUrl = 'https://lpqbbjcwdycanpkjlkvu.supabase.co';

  // Supabase anon/public key
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxwcWJiamN3ZHljYW5wa2psa3Z1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM4MzMxMjQsImV4cCI6MjA3OTQwOTEyNH0.k6227FWAyoxbUyLenNWfu1NONoE2jwnptjKTI9LioC0';

  static bool _isInitialized = false;

  /// Check if Supabase is initialized
  static bool get isInitialized => _isInitialized;

  /// Initialize Supabase
  static Future<void> initialize() async {
    try {
      // Test network connectivity first
      await _testNetworkConnectivity();
      
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
        realtimeClientOptions: const RealtimeClientOptions(
          logLevel: RealtimeLogLevel.info,
        ),
      );
      
      _isInitialized = true;
      print('Supabase initialized successfully');
    } catch (e) {
      _isInitialized = false;
      print('Supabase initialization failed: $e');
      rethrow;
    }
  }

  /// Test network connectivity to Supabase
  static Future<void> _testNetworkConnectivity() async {
    try {
      print('Testing network connectivity to Supabase...');
      final uri = Uri.parse(supabaseUrl);
      final socket = await Socket.connect(
        uri.host,
        443,
        timeout: const Duration(seconds: 10),
      );
      await socket.close();
      print('Network connectivity test: SUCCESS');
    } catch (e) {
      print('Network connectivity test: FAILED - $e');
      print('Possible causes:');
      print('1. Firewall or antivirus blocking the connection');
      print('2. Network proxy configuration issues');
      print('3. VPN interference');
      print('4. DNS cache issues (try: ipconfig /flushdns)');
      rethrow;
    }
  }

  /// Get the Supabase client instance
  /// Returns null if Supabase is not initialized
  static SupabaseClient? get client {
    if (!_isInitialized) {
      print('Warning: Attempting to access Supabase client before initialization');
      return null;
    }
    return Supabase.instance.client;
  }
}
