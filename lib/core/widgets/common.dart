import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/data/models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../i18n/locale_provider.dart';
import '../theme/app_theme.dart';
import 'blinking_dot.dart';
import 'popups.dart';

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

enum BadgeKind { pending, ok, done, error, info }

/// Small status label (Pending / Paid / Recorded ...), after Ken's picture
/// (2026-12-23): very light fill, thin line of the same colour, dark text
/// and a faint shadow. Peach = waiting, mint = paid or approved, lime =
/// recorded, red = recording or declined, blue = information.
class StatusBadge extends StatelessWidget {
  const StatusBadge(
    this.label, {
    super.key,
    required this.kind,
    this.blinking = false,
  });
  final String label;
  final BadgeKind kind;

  /// A blinking dot before the text (Recording).
  final bool blinking;

  @override
  Widget build(BuildContext context) {
    final (bg, line, fg) = switch (kind) {
      BadgeKind.pending => (0xFFFEF4ED, 0xFFE9CDBB, 0xFF3A1A08),
      BadgeKind.ok => (0xFFEDFFF7, 0xFFA9E2C8, 0xFF05402A),
      BadgeKind.done => (0xFFF4FFEC, 0xFFC4E3A0, 0xFF3D5A12),
      BadgeKind.error => (0xFFFFF2F1, 0xFFF0C1BC, 0xFFA4271D),
      BadgeKind.info => (0xFFF1F7FE, 0xFFBFD5EC, 0xFF17405F),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: BoxDecoration(
        color: Color(bg),
        border: Border.all(color: Color(line)),
        borderRadius: BorderRadius.circular(99),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14172B3A),
            offset: Offset(0, 1),
            blurRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (blinking) ...[
            BlinkingDot(color: Color(fg)),
            const SizedBox(width: 7),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: Color(fg),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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
      BadgeKind.ok ||
      BadgeKind.done => (s.okBg, s.okFg, Icons.check_circle_outline),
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

/// Globe button: each tap switches between English and Filipino, no menu
/// (Ken, 2026-12-22).
class LanguageSwitch extends ConsumerWidget {
  const LanguageSwitch({super.key, this.color});
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final toFilipino = ref.watch(localeProvider).languageCode != 'fil';
    return IconButton(
      // Says what a tap does, e.g. "Language: Filipino".
      tooltip:
          '${l10n.languageLabel}: ${toFilipino ? l10n.filipino : l10n.english}',
      icon: Icon(Icons.language, color: color),
      onPressed: () => ref
          .read(localeProvider.notifier)
          .set(Locale(toFilipino ? 'fil' : 'en')),
    );
  }
}

/// Asks before a destructive or leaving action (Log out, Delete entry):
/// Cancel on the left, the action on the right – red, or navy when it is not
/// a [danger].
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  bool danger = true,
}) async =>
    await showRedesignPopup<bool>(
      context,
      dismissible: true,
      fadeOut: true,
      child: Builder(
        builder: (context) => _MessagePopup(
          title: title,
          body: body,
          actions: PopupActions(
            danger: danger,
            cancelLabel: AppLocalizations.of(context).cancel,
            label: confirmLabel,
            onPressed: () => Navigator.pop(context, true),
          ),
        ),
      ),
    ) ??
    false;

/// Title with X, a text, and the buttons.
class _MessagePopup extends StatelessWidget {
  const _MessagePopup({
    required this.title,
    required this.body,
    required this.actions,
  });
  final String title, body;
  final Widget actions;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(18),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PopupHeader(title),
        const SizedBox(height: 6),
        Text(
          body,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Brand.muted),
        ),
        const SizedBox(height: 16),
        actions,
      ],
    ),
  );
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
  AppError.notAccepted => l10n.errNotAccepted,
  AppError.notEmployee => l10n.inactiveError,
  AppError.tooManySignups => l10n.tooManySignups,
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
    this.icon,
    this.arrow = Icons.arrow_drop_down,
  });

  /// Optional icon at the start of the box.
  final IconData? icon;
  final IconData arrow;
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
        icon: icon,
        arrow: arrow,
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
    required this.icon,
    required this.arrow,
    required this.onSelected,
  });
  final IconData? icon;
  final IconData arrow;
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
        prefixIcon: widget.icon == null ? null : Icon(widget.icon),
        suffixIcon: RotationTransition(
          turns: Tween(
            begin: 0.0,
            end: 0.5,
          ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeInOut)),
          child: Icon(widget.arrow),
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
            : Text(
                label,
                key: const ValueKey('label'),
                textAlign: TextAlign.center,
              ),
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
    final offline = e.error == AppError.noInternet;
    await showRedesignPopup<void>(
      context,
      dismissible: true,
      fadeOut: true,
      child: Builder(
        builder: (context) => _MessagePopup(
          title: offline ? l10n.logoutOfflineTitle : l10n.errorGeneric,
          body: offline ? l10n.logoutOfflineBody : errorText(l10n, e.error),
          actions: FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.ok),
          ),
        ),
      ),
    );
  }
}

/// Maximum characters per kind of text box (Ken, 2026-12-17). Kept at or
/// below the database limits (full name 100, address 300, GCash 20).
abstract final class FieldLimits {
  static const name = 60;
  static const email = 50; // a Gmail address is at most about 40
  static const mobile = 13; // 0917 123 4567
  static const gcash = 13;
  static const address = 100;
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

/// Always shows "23/100" under a text box (Address – Ken, 2026-12-23).
Widget? fullCounter(
  BuildContext context, {
  required int currentLength,
  required int? maxLength,
  required bool isFocused,
}) => Text(
  '$currentLength/$maxLength',
  style: TextStyle(
    fontSize: 12,
    color: currentLength >= (maxLength ?? 0)
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.onSurfaceVariant,
  ),
);

/// No counter: the box formats and limits what is typed itself.
Widget? noCounter(
  BuildContext context, {
  required int currentLength,
  required int? maxLength,
  required bool isFocused,
}) => null;
