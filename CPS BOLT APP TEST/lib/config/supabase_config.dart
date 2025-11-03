import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase configuration and initialization
class SupabaseConfig {
  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: 'https://eahtfxwogryghqyehmbx.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVhaHRmeHdvZ3J5Z2hxeWVobWJ4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIwMTM0MzQsImV4cCI6MjA3NzU4OTQzNH0.F47vcSHQphTb8B-CHLNFLzU1srcgvAA0au9OQrd4eyk',
    );
  }
}
