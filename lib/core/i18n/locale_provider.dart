import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/data/device_store.dart';

/// Supported UI languages: English and Filipino.
const supportedAppLocales = [Locale('en'), Locale('fil')];

/// The language shown. Before sign-in it is the one chosen on this phone;
/// after sign-in it follows the user's profile.
final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final saved = ref.read(deviceStoreProvider).language();
    return Locale(saved == 'fil' ? 'fil' : 'en');
  }

  void set(Locale locale) {
    state = locale;
    ref.read(deviceStoreProvider).saveLanguage(locale.languageCode);
  }
}
