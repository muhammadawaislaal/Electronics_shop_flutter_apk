import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:groccery/core/config/env.dart';

/// Call once during app startup, before [runApp].
Future<void> initSupabase() async {
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
  );
}

/// Shorthand accessor for the initialized Supabase client.
SupabaseClient get supabase => Supabase.instance.client;
