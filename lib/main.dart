import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/auth/data/device_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Only the quick local settings are loaded before the first screen.
  // Supabase (which restores the saved sign-in and may need the internet)
  // starts in the background: see core/startup/backend_ready.dart.
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      // No silent automatic retries: a failed request shows its error and a
      // "Try again" button instead of a spinner that never ends (Ken, 2026-12-17).
      retry: (_, _) => null,
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const DGarmentsApp(),
    ),
  );
}
