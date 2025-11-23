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

  /// Initialize Supabase
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      realtimeClientOptions: const RealtimeClientOptions(
        logLevel: RealtimeLogLevel.info,
      ),
    );
  }

  /// Get the Supabase client instance
  static SupabaseClient get client => Supabase.instance.client;
}
