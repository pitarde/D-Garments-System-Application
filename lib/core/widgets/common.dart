import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/data/models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../i18n/locale_provider.dart';
import '../theme/app_theme.dart';
import 'screen_frame.dart';

/// The Dina's Garments logo (needle, thread and folded cloth).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 96});
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: "Dina's Garments",
      image: true,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(6),
        child: Image.asset(
          'assets/images/logo_clear.png',
          height: height,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

enum BadgeKind { pending, ok, error, info }

/// Small coloured status label (Pending / Approved / Declined ...).
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.label, {super.key, required this.kind});
  final String label;
  final BadgeKind kind;

  @override
  Widget build(BuildContext context) {
    final s = context.statusColors;
    final (bg, fg) = switch (kind) {
      BadgeKind.pending => (s.pendingBg, s.pendingFg),
      BadgeKind.ok => (s.okBg, s.okFg),
      BadgeKind.error => (s.errorBg, s.errorFg),
      BadgeKind.info => (s.infoBg, s.infoFg),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 13),
      ),
    );
  }
}

/// A coloured message box for errors, warnings and confirmations.
class NoticeBox extends StatelessWidget {
  const NoticeBox(
    this.text, {
    super.key,
    this.kind = BadgeKind.info,
    this.icon,
  });
  final String text;
  final BadgeKind kind;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final s = context.statusColors;
    final (bg, fg, defaultIcon) = switch (kind) {
      BadgeKind.pending => (s.pendingBg, s.pendingFg, Icons.schedule),
      BadgeKind.ok => (s.okBg, s.okFg, Icons.check_circle_outline),
      BadgeKind.error => (s.errorBg, s.errorFg, Icons.error_outline),
      BadgeKind.info => (s.infoBg, s.infoFg, Icons.info_outline),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon ?? defaultIcon, color: fg, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text, style: TextStyle(color: fg, fontSize: 15)),
            ),
          ],
        ),
      ),
    );
  }
}

/// English/Filipino switch in the app bar.
class LanguageMenu extends ConsumerWidget {
  const LanguageMenu({super.key, this.onChanged});

  /// Called after the language changes (e.g. to save it to the profile).
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      tooltip: l10n.languageLabel,
      icon: const Icon(Icons.language),
      onSelected: (code) {
        ref.read(localeProvider.notifier).set(Locale(code));
        onChanged?.call(code);
      },
      itemBuilder: (context) => [
        PopupMenuItem(value: 'en', child: Text(l10n.english)),
        PopupMenuItem(value: 'fil', child: Text(l10n.filipino)),
      ],
    );
  }
}

/// Asks before a destructive or leaving action; the safe choice is first
/// and focused (screen layout check, point 7). Width capped at 420 dp.
/// A confirm pop-up with the buttons side by side (Ken's rule, same as
/// Add output): Cancel on the left with a red outline, the action on the
/// right – navy, or red when [destructive]. Optional [extra] content (e.g.
/// a payment method choice) goes between the text and the buttons; the
/// middle scrolls on a short screen.
Future<bool> confirmSideBySide(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  bool destructive = false,
  Widget? extra,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final t = Theme.of(context).textTheme;
      final red = Theme.of(context).colorScheme.error;
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: kContentMaxWidth,
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: t.titleLarge?.copyWith(
                      color: Brand.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(body, style: t.bodyLarge),
                        ?extra,
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        autofocus: true,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: red,
                          side: BorderSide(color: red, width: 1.4),
                        ),
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(l10n.cancel),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        style: destructive
                            ? FilledButton.styleFrom(backgroundColor: red)
                            : null,
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(confirmLabel),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  return result ?? false;
}

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 10),
              Text(body, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 20),
              OutlinedButton(
                autofocus: true,
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              const SizedBox(height: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text(confirmLabel),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return result ?? false;
}

/// The text shown for each [AppError].
String errorText(AppLocalizations l10n, AppError error) => switch (error) {
  AppError.noInternet => l10n.errorNoInternet,
  AppError.alreadyRegistered => l10n.errorAlreadyRegistered,
  AppError.requestPending => l10n.errorRequestPending,
  AppError.requestDeclined => l10n.errorRequestDeclined,
  AppError.notRegistered => l10n.notRegisteredError,
  AppError.inactive => l10n.inactiveError,
  AppError.canceled => l10n.signInCanceled,
  AppError.autoLoggedOut => l10n.autoLoggedOut,
  AppError.googleNotConfigured => l10n.googleNotConfigured,
  AppError.gcashRequired => l10n.gcashRequired,
  AppError.wrongLogin => l10n.wrongLogin,
  AppError.tooManyTries => l10n.tooManyTries,
  AppError.codeInvalid => l10n.codeInvalid,
  AppError.weakPassword => l10n.weakPassword,
  AppError.wrongOldPassword => l10n.wrongOldPassword,
  AppError.samePassword => l10n.samePassword,
  AppError.alreadyTimedOut => l10n.errAlreadyTimedOut,
  AppError.dayClosed => l10n.errDayClosed,
  AppError.zeroReasonRequired => l10n.zeroReasonRequired,
  AppError.requestOpen => l10n.waitForPayment,
  AppError.nothingToRequest => l10n.nothingToRequest,
  AppError.operationNotAllowed => l10n.errOperationNotAllowed,
  AppError.piecesInvalid => l10n.piecesInvalid,
  AppError.notYourRequest => l10n.notYourRequest,
  AppError.ratePending => l10n.errRatePending,
  AppError.alreadyPaid => l10n.errAlreadyPaid,
  AppError.noRateForPaid => l10n.noRateForPaid,
  AppError.timeInTooEarly => l10n.timeInOpensAt5,
  AppError.generic => l10n.errorGeneric,
};

/// Form dropdown (Ken, 2026-12-17). Same look as the text fields (white fill,
/// soft border). The list is exactly as wide as its box, unfolds smoothly
/// downward when it opens and folds back up when it closes (it opens upward
/// instead when there is no room below). The chosen option has a tick; rows
/// are 48 dp. Tap outside or press Esc to close.
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hint,
    this.validator,
  });
  final String label;
  final String? hint;
  final T? value;
  final List<(T, String)> options;
  final ValueChanged<T?> onChanged;
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) {
    return FormField<T>(
      initialValue: value,
      validator: validator,
      builder: (state) => _AnimatedDropdownField<T>(
        label: label,
        hint: hint,
        value: state.value,
        options: options,
        errorText: state.errorText,
        onSelected: (v) {
          state.didChange(v);
          onChanged(v);
        },
      ),
    );
  }
}

class _AnimatedDropdownField<T> extends StatefulWidget {
  const _AnimatedDropdownField({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.options,
    required this.errorText,
    required this.onSelected,
  });
  final String label;
  final String? hint;
  final T? value;
  final List<(T, String)> options;
  final String? errorText;
  final ValueChanged<T> onSelected;

  @override
  State<_AnimatedDropdownField<T>> createState() =>
      _AnimatedDropdownFieldState<T>();
}

class _AnimatedDropdownFieldState<T> extends State<_AnimatedDropdownField<T>>
    with SingleTickerProviderStateMixin {
  static const _rowHeight = 48.0;
  static const _maxListHeight = 5 * _rowHeight + 16;

  final _link = LayerLink();
  final _portal = OverlayPortalController();
  final _fieldKey = GlobalKey();
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    reverseDuration: const Duration(milliseconds: 170),
  );
  bool _openUp = false;
  Size _fieldSize = Size.zero;

  bool get _isOpen => _portal.isShowing;

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _open() {
    final box = _fieldKey.currentContext!.findRenderObject()! as RenderBox;
    _fieldSize = box.size;
    final top = box.localToGlobal(Offset.zero).dy;
    final screen = MediaQuery.sizeOf(context).height;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final listHeight = _listHeight();
    final below = screen - keyboard - (top + _fieldSize.height);
    _openUp = below < listHeight + 8 && top > below;
    setState(() {});
    _portal.show();
    _anim.forward(from: _anim.value);
  }

  Future<void> _close() async {
    if (!_isOpen) return;
    await _anim.reverse();
    if (mounted && _portal.isShowing) {
      _portal.hide();
      setState(() {});
    }
  }

  double _listHeight() => (widget.options.length * _rowHeight + 16)
      .clamp(0, _maxListHeight)
      .toDouble();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = widget.options
        .where((o) => o.$1 == widget.value)
        .firstOrNull;

    final field = InputDecorator(
      isFocused: _isOpen,
      isEmpty: selected == null,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        errorText: widget.errorText,
        filled: true,
        fillColor: theme.inputDecorationTheme.fillColor ?? scheme.surface,
        suffixIcon: RotationTransition(
          turns: Tween(
            begin: 0.0,
            end: 0.5,
          ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeInOut)),
          child: const Icon(Icons.arrow_drop_down),
        ),
      ),
      child: selected == null
          ? null
          : Text(selected.$2, overflow: TextOverflow.ellipsis),
    );

    final list = Material(
      type: MaterialType.transparency,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: _listHeight()),
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          shrinkWrap: true,
          children: [
            for (final (v, text) in widget.options)
              InkWell(
                onTap: () {
                  widget.onSelected(v);
                  _close();
                },
                child: Container(
                  constraints: const BoxConstraints(minHeight: _rowHeight),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  color: v == widget.value
                      ? scheme.primary.withValues(alpha: 0.08)
                      : null,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          text,
                          style: TextStyle(
                            fontWeight: v == widget.value
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (v == widget.value)
                        Icon(Icons.check, size: 20, color: scheme.primary),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: (context) {
          final curve = CurvedAnimation(
            parent: _anim,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return Stack(
            children: [
              // Tap anywhere else to close.
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _close,
                ),
              ),
              CompositedTransformFollower(
                link: _link,
                showWhenUnlinked: false,
                targetAnchor: _openUp
                    ? Alignment.topLeft
                    : Alignment.bottomLeft,
                followerAnchor: _openUp
                    ? Alignment.bottomLeft
                    : Alignment.topLeft,
                offset: Offset(0, _openUp ? -4 : 4),
                child: SizedBox(
                  width: _fieldSize.width, // exactly as wide as the box
                  child: FadeTransition(
                    opacity: curve,
                    // The white rounded card and its shadow sit OUTSIDE the
                    // unfolding part, so the shadow always has the same
                    // rounded corners as the white list (no grey square
                    // corners, Ken 2026-12-17).
                    child: Material(
                      key: const ValueKey('dropdown-list'),
                      elevation: 6,
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      clipBehavior: Clip.antiAlias,
                      // Unfolds down (or up) and folds back the same way.
                      child: SizeTransition(
                        sizeFactor: curve,
                        alignment: _openUp
                            ? Alignment.bottomCenter
                            : Alignment.topCenter,
                        child: list,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        child: Shortcuts(
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
          },
          child: Actions(
            actions: {
              DismissIntent: CallbackAction<DismissIntent>(
                onInvoke: (_) => _close(),
              ),
            },
            child: Semantics(
              button: true,
              expanded: _isOpen,
              child: InkWell(
                key: _fieldKey,
                borderRadius: BorderRadius.circular(10),
                onTap: () => _isOpen ? _close() : _open(),
                child: field,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The main (filled) button of a screen – one look and one animation
/// everywhere (Ken, 2026-12-17): navy pill (theme), ripple on tap, and while
/// [busy] the label turns smoothly into a white spinner. It stays navy while
/// busy (not greyed out) and ignores taps.
/// Round icon-only action button (Ken, 2026-12-19: Add output and Request
/// payment). 64 dp, navy like the main button. [tooltip] is shown on long
/// press and read by screen readers, because there is no text on it.
/// [busy] shows a spinner and ignores taps.
class RoundActionButton extends StatelessWidget {
  const RoundActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.busy = false,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: 64,
      child: FloatingActionButton(
        heroTag: null,
        tooltip: tooltip,
        shape: const CircleBorder(),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        onPressed: busy ? null : onPressed,
        child: busy
            ? SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.6,
                  color: scheme.onPrimary,
                ),
              )
            : Icon(icon, size: 32),
      ),
    );
  }
}

class MainButton extends StatelessWidget {
  const MainButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilledButton(
      style: FilledButton.styleFrom(
        disabledBackgroundColor: busy ? scheme.primary : null,
        disabledForegroundColor: busy ? scheme.onPrimary : null,
      ),
      onPressed: busy ? null : onPressed,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween(begin: 0.8, end: 1.0).animate(animation),
            child: child,
          ),
        ),
        child: busy
            ? SizedBox.square(
                key: const ValueKey('busy'),
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: scheme.onPrimary,
                  semanticsLabel: label,
                ),
              )
            : Text(label, key: const ValueKey('label')),
      ),
    );
  }
}

/// Log out with a confirmation; needs internet (Ken, 2026-12-17). Offline,
/// the person stays signed in and is told to connect and try again.
Future<void> confirmAndLogOut(
  BuildContext context,
  Future<void> Function() logOut,
) async {
  final l10n = AppLocalizations.of(context);
  final ok = await confirmAction(
    context,
    title: l10n.logoutConfirmTitle,
    body: l10n.logoutConfirmBody,
    confirmLabel: l10n.logout,
  );
  if (!ok || !context.mounted) return;
  try {
    await logOut();
  } on AppException catch (e) {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
        icon: Icon(Icons.wifi_off, color: Theme.of(context).colorScheme.error),
        title: Text(
          e.error == AppError.noInternet
              ? l10n.logoutOfflineTitle
              : l10n.errorGeneric,
        ),
        content: Text(
          e.error == AppError.noInternet
              ? l10n.logoutOfflineBody
              : errorText(l10n, e.error),
        ),
        actions: [
          FilledButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }
}

/// Maximum characters per kind of text box (Ken, 2026-12-17). Kept at or
/// below the database limits (full name 100, address 300, GCash 20).
abstract final class FieldLimits {
  static const name = 60;
  static const email = 50; // a Gmail address is at most about 40
  static const mobile = 20;
  static const gcash = 20;
  static const address = 200;
  static const password = 64;
  static const code = 10;
  static const reason = 200;
  static const search = 60;
  static const payNote = 120;
}

/// Shows "58/60" under a text box only when it is close to its limit (80%+),
/// so normal forms stay calm; red when the limit is reached.
Widget? nearLimitCounter(
  BuildContext context, {
  required int currentLength,
  required int? maxLength,
  required bool isFocused,
}) {
  if (maxLength == null || currentLength < (maxLength * 0.8).floor()) {
    return null;
  }
  final full = currentLength >= maxLength;
  return Text(
    '$currentLength/$maxLength',
    style: TextStyle(
      fontSize: 12,
      fontWeight: full ? FontWeight.w700 : FontWeight.w400,
      color: full
          ? Theme.of(context).colorScheme.error
          : Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}
