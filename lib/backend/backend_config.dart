import 'package:supabase_flutter/supabase_flutter.dart';

/// Supply values with --dart-define at build time.
/// Never include the Supabase service_role key in a mobile application.
class BackendConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  static Future<void> initialize() async {
    if (isConfigured) {
      await Supabase.initialize(url: url, anonKey: anonKey);
    }
  }
}
