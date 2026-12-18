import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env.dart';

/// Starts Supabase (and restores the saved sign-in) in the background, so
/// the app can draw its loading screen at once instead of keeping Android's
/// logo screen up while it waits (Ken, 2026-12-17: logo step too slow).
/// Everything that talks to Supabase waits for this first.
final backendReadyProvider = FutureProvider<void>((ref) async {
  if (!Env.isSupabaseConfigured) return;
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabasePublishableKey,
  );
});
