import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';

/// Provides safe access to the initialized [SupabaseClient] when configured.
///
/// Returns `null` when `.env` values have not been provided yet so the UI can
/// still be previewed cleanly without crashing.
final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  if (!AppConfig.isSupabaseConfigured) {
    return null;
  }
  return Supabase.instance.client;
});
