import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';

/// Whether the app can reach the server right now. The data controllers set
/// it after every server call; the "You're offline" bar shows when false.
final onlineProvider = NotifierProvider<OnlineNotifier, bool>(
  OnlineNotifier.new,
);

class OnlineNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void set(bool online) {
    if (state != online) state = online;
  }
}

/// A short message shown at the bottom as a toast (Ken, 2026-12-20: errors
/// and notes appear as toasts, not as boxes that stay on the screen). The
/// text is made when shown, so it follows the app language.
class Toast {
  const Toast(this.id, this.text);
  final int id;
  final String Function(AppLocalizations l10n) text;
}

final toastProvider = NotifierProvider<ToastNotifier, Toast?>(
  ToastNotifier.new,
);

class ToastNotifier extends Notifier<Toast?> {
  int _next = 1;

  @override
  Toast? build() => null;

  void show(String Function(AppLocalizations l10n) text) =>
      state = Toast(_next++, text);
}
