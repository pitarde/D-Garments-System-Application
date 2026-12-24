import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'common.dart';
import 'screen_frame.dart';
import '../../l10n/generated/app_localizations.dart';

/// Pop-ups, bottom sheets and motion of the redesigned Record Input (GPT's
/// `Record Input - Claude Implementation Report.md`, 2026-12-22). Every
/// animation is skipped when the phone's "Remove animations" is on.

/// The draft's cubic-bezier(.22, 1, .36, 1).
const kPopCurve = Cubic(.22, 1, .36, 1);
const kExitTime = Duration(milliseconds: 165);

bool noMotion(BuildContext context) => MediaQuery.disableAnimationsOf(context);

/// The redesign's boxes and buttons: 12 dp corners, light boxes with a thin
/// line. [buttonHeight] is 52 on the page and 48 inside cards and pop-ups.
ThemeData redesignTheme(ThemeData base, {double buttonHeight = 48}) {
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: c, width: w),
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  const text = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);
  const padding = EdgeInsets.symmetric(horizontal: 12);
  return base.copyWith(
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Brand.background,
      hintStyle: const TextStyle(color: Brand.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border(Brand.line),
      enabledBorder: border(Brand.line),
      focusedBorder: border(Brand.teal, 2),
      errorBorder: border(Brand.error),
      focusedErrorBorder: border(Brand.error, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: Size.fromHeight(buttonHeight),
        padding: padding,
        shape: shape,
        textStyle: text,
        disabledBackgroundColor: const Color(0xFFE7EDF1),
        disabledForegroundColor: Brand.muted,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: Size.fromHeight(buttonHeight),
        padding: padding,
        foregroundColor: Brand.navy,
        side: const BorderSide(color: Brand.line),
        shape: shape,
        textStyle: text,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        foregroundColor: Brand.tealInk,
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

class _PopupRoute<T> extends RawDialogRoute<T> {
  _PopupRoute({
    required super.pageBuilder,
    required super.transitionBuilder,
    required super.barrierLabel,
    required Duration enter,
    required this.exit,
    // A tap outside closes the sheets (Ken, 2026-12-23) and the pop-ups
    // without anything typed. The Add output form does not close: a stray tap would lose what was typed.
    required super.barrierDismissible,
  }) : super(barrierColor: const Color(0x68172B3A), transitionDuration: enter);
  final Duration exit;

  @override
  Duration get reverseTransitionDuration => exit;
}

/// Opens [child] as a centred pop-up or, with [sheet], as a bottom sheet.
/// Completes after the closing animation, so what changed on the page
/// behind can then be seen moving. Sheets, and pop-ups that are
/// [dismissible], also close with a tap outside. [fadeOnly] = no scaling
/// (History); [fadeOut] = no scaling when closing (Profile). [list] = it
/// shows a list: it stops growing at [kListPopupMaxHeight].
Future<T?> showRedesignPopup<T>(
  BuildContext context, {
  required Widget child,
  bool sheet = false,
  bool dismissible = false,
  bool fadeOnly = false,
  bool fadeOut = false,
  bool list = false,
}) {
  final still = noMotion(context);
  final route = _PopupRoute<T>(
    barrierDismissible: sheet || dismissible,
    enter: still
        ? Duration.zero
        : Duration(milliseconds: sheet ? 230 : (fadeOnly ? 170 : 190)),
    exit: still
        ? Duration.zero
        : (fadeOnly || fadeOut ? const Duration(milliseconds: 150) : kExitTime),
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    pageBuilder: (context, _, _) => Theme(
      data: redesignTheme(Theme.of(context)),
      child: _PopupBox(sheet: sheet, list: list, child: child),
    ),
    transitionBuilder: (_, animation, _, child) => AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (_, child) {
        if (fadeOnly ||
            (fadeOut && animation.status == AnimationStatus.reverse)) {
          return Opacity(
            opacity: Curves.easeOut.transform(animation.value),
            child: child,
          );
        }
        final leaving = animation.status == AnimationStatus.reverse;
        final v = leaving
            ? 1 - Curves.easeIn.transform(1 - animation.value)
            : kPopCurve.transform(animation.value);
        return Opacity(
          opacity: v.clamp(0, 1),
          child: sheet
              ? Transform.translate(
                  offset: Offset(0, 36 * (1 - v)),
                  child: child,
                )
              : Transform.scale(
                  scale: 1 - (leaving ? .05 : .03) * (1 - v),
                  child: child,
                ),
        );
      },
    ),
  );
  Navigator.of(context, rootNavigator: true).push(route);
  return route.completed;
}

/// Plays the pop-in of the open pop-up again, for another view inside it
/// (Edit, Delete, Add missing – Ken, 2026-12-23: they pop up, no slide).
void popInAgain(BuildContext context) =>
    context.findAncestorStateOfType<_PopupBoxState>()?._popIn();

class _PopupBox extends StatefulWidget {
  const _PopupBox({
    required this.sheet,
    required this.list,
    required this.child,
  });
  final bool sheet, list;
  final Widget child;

  @override
  State<_PopupBox> createState() => _PopupBoxState();
}

class _PopupBoxState extends State<_PopupBox>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 190),
    value: 1,
  );

  void _popIn() {
    if (!noMotion(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: _box(context),
    builder: (_, child) {
      final v = kPopCurve.transform(_c.value).clamp(0.0, 1.0);
      return Opacity(
        opacity: v,
        child: Transform.scale(scale: .92 + .08 * v, child: child),
      );
    },
  );

  Widget _box(BuildContext context) {
    final sheet = widget.sheet;
    final child = widget.child;
    final height = MediaQuery.sizeOf(context).height;
    return SafeArea(
      bottom: !sheet, // the sheet's white reaches the bottom edge
      child: Dialog(
        alignment: sheet ? Alignment.bottomCenter : Alignment.center,
        insetPadding: sheet
            ? EdgeInsets.zero
            // A list has a table with many columns: a little wider.
            : EdgeInsets.symmetric(
                horizontal: widget.list ? 12 : 20,
                vertical: 16,
              ),
        backgroundColor: Colors.white,
        elevation: 12,
        shadowColor: Brand.navy.withValues(alpha: .4),
        clipBehavior: Clip.antiAlias,
        // At once, or the typed box is scrolled into view too early and the
        // keyboard then covers it.
        insetAnimationDuration: Duration.zero,
        shape: RoundedRectangleBorder(
          borderRadius: sheet
              ? const BorderRadius.vertical(top: Radius.circular(23))
              : BorderRadius.circular(21),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: sheet || height < 500
                ? kContentMaxWidth
                : (widget.list ? 384 : 350),
            // A phone held sideways needs nearly all of its height.
            maxHeight: math.min(
              height * (height < 500 ? .96 : .85),
              widget.list ? kListPopupMaxHeight : double.infinity,
            ),
          ),
          child: SafeArea(
            top: false,
            bottom: sheet,
            left: false,
            right: false,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Pop-ups with a list (`list: true`) are as tall as their list, up to this
/// (Ken, 2026-12-24): with more lines, the size stays
/// and the list scrolls. A short phone makes it smaller.
const double kListPopupMaxHeight = 606;

/// Title and the round X.
class PopupHeader extends StatelessWidget {
  const PopupHeader(
    this.title, {
    super.key,
    this.sheet = false,
    this.locked = false,
  });
  final String title;
  final bool sheet;

  /// Sending: the X is off until there is an answer.
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Brand.navy,
                fontWeight: FontWeight.w800,
                letterSpacing: -.4,
                height: 1.15,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        IconButton(
          tooltip: AppLocalizations.of(context).closeLabel,
          style: roundIconStyle,
          onPressed: locked ? null : () => Navigator.pop(context),
          icon: const Icon(Icons.close, size: 20),
        ),
      ],
    );
    if (!sheet) return row;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30,
          height: 3,
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Brand.line,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        row,
      ],
    );
  }
}

/// White circle with a thin line (the bell and the X); 48 dp to touch.
final roundIconStyle = IconButton.styleFrom(
  backgroundColor: Colors.white,
  foregroundColor: Brand.navy,
  side: const BorderSide(color: Brand.line),
  shape: const CircleBorder(),
  fixedSize: const Size.square(44),
  tapTargetSize: MaterialTapTargetSize.padded,
);

/// The compact main action at the right above the tabs (Add output, Request
/// payment).
final compactActionStyle = ButtonStyle(
  minimumSize: const WidgetStatePropertyAll(Size(0, 52)),
  padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
  elevation: WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.disabled) ? 0 : 3,
  ),
  shadowColor: WidgetStatePropertyAll(Brand.navy.withValues(alpha: .4)),
);

/// Cancel (left) and the main action (right), the same width.
class PopupActions extends StatelessWidget {
  const PopupActions({
    super.key,
    required this.cancelLabel,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.danger = false,
    this.onCancel,
  });
  final String cancelLabel, label;

  /// Instead of closing the pop-up (back to the view before).
  final VoidCallback? onCancel;

  /// Red main action (Log out, Delete).
  final bool danger;

  /// Sending: a spinner on the main button, Cancel off.
  final bool busy;

  /// Null = not ready yet (greyed out).
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final main = MainButton(label: label, busy: busy, onPressed: onPressed);
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: busy ? null : onCancel ?? () => Navigator.pop(context),
            child: Text(cancelLabel, textAlign: TextAlign.center),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: danger
              ? Theme(
                  data: theme.copyWith(
                    filledButtonTheme: FilledButtonThemeData(
                      style: theme.filledButtonTheme.style?.copyWith(
                        backgroundColor: const WidgetStatePropertyAll(
                          Brand.error,
                        ),
                      ),
                    ),
                  ),
                  child: main,
                )
              : main,
        ),
      ],
    );
  }
}

/// Two or more choices side by side: a white bar, the chosen one navy with
/// white text (Ken, 2026-12-23): Awaiting | Paid, All | Inside | Outside,
/// Cash | GCash.
class ChoiceSwitch<T> extends StatelessWidget {
  const ChoiceSwitch({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.icons = const {},
  });
  final List<(T, String)> options;
  final T value;

  /// Optional icon before a choice's text (Cash, GCash).
  final Map<T, IconData> icons;

  /// Null = off (while saving).
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: Brand.line),
      borderRadius: BorderRadius.circular(12),
    ),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (v, label) in options)
            Expanded(
              child: Semantics(
                inMutuallyExclusiveGroup: true,
                checked: v == value,
                child: Material(
                  color: v == value ? Brand.navy : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: onChanged == null ? null : () => onChanged!(v),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (icons[v] case final icon?) ...[
                            Icon(
                              icon,
                              size: 20,
                              color: v == value ? Colors.white : Brand.navy,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Flexible(
                            child: Text(
                              label,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: v == value
                                        ? Colors.white
                                        : Brand.navy,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// The compact Sort by menu: one choice, or [all] of them (null). No counts
/// and no motion (the drafts). A chosen one is named on the button, so it is
/// clear why some rows are not in the list.
class SortMenu<T extends Object> extends StatefulWidget {
  const SortMenu({
    super.key,
    required this.all,
    required this.options,
    required this.value,
    required this.onSelected,
    this.focusNode,
  });
  final String all;
  final List<(T, String)> options;
  final T? value;
  final ValueChanged<T?> onSelected;
  final FocusNode? focusNode;

  @override
  State<SortMenu<T>> createState() => _SortMenuState<T>();
}

class _SortMenuState<T extends Object> extends State<SortMenu<T>> {
  bool _open = false;
  final _own = FocusNode();
  FocusNode get _focus => widget.focusNode ?? _own;

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final choices = <(T?, String)>[(null, widget.all), ...widget.options];
    final chosen = choices.firstWhere((c) => c.$1 == widget.value).$2;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );
    return MenuAnchor(
      childFocusNode: _focus,
      onOpen: () => setState(() => _open = true),
      onClose: () => setState(() => _open = false),
      style: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(Colors.white),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(6),
        shadowColor: WidgetStatePropertyAll(Brand.navy.withValues(alpha: .4)),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(4)),
        shape: WidgetStatePropertyAll(
          shape.copyWith(side: const BorderSide(color: Brand.line)),
        ),
      ),
      menuChildren: [
        for (final (f, name) in choices)
          MenuItemButton(
            style: MenuItemButton.styleFrom(
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: shape,
              foregroundColor: f == widget.value ? Brand.navy : Brand.ink,
              backgroundColor: f == widget.value ? Brand.softBlue : null,
              textStyle: TextStyle(
                fontSize: 14,
                fontWeight: f == widget.value
                    ? FontWeight.w700
                    : FontWeight.w400,
              ),
            ),
            onPressed: () => widget.onSelected(f),
            child: Semantics(selected: f == widget.value, child: Text(name)),
          ),
      ],
      builder: (context, menu, _) => Semantics(
        expanded: _open,
        child: OutlinedButton(
          focusNode: _focus,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 38),
            padding: const EdgeInsets.only(left: 10, right: 6),
            backgroundColor: Colors.white,
            foregroundColor: Brand.navy,
            side: const BorderSide(color: Brand.line),
            shape: shape,
            tapTargetSize: MaterialTapTargetSize.padded,
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  widget.value == null
                      ? l10n.sortBy
                      : '${l10n.sortBy}: $chosen',
                ),
              ),
              const SizedBox(width: 3),
              Icon(
                _open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                size: 20,
                color: Brand.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small bold label above a box (give the box the same Semantics label).
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 5),
    child: ExcludeSemantics(
      child: Text(
        text,
        style: const TextStyle(
          color: Brand.navy,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

/// Fades its child in once while it rises [distance] into place. Without
/// [play] the child is simply there. A new key plays it again.
class RiseIn extends StatefulWidget {
  const RiseIn({
    super.key,
    required this.play,
    required this.child,
    this.distance = 4,
    this.slide = 0,
    this.from = .45,
    this.duration = const Duration(milliseconds: 230),
  });
  final bool play;
  final double distance;

  /// Sideways start: +24 comes in from the right, -24 from the left.
  final double slide;

  /// Opacity at the start.
  final double from;
  final Duration duration;
  final Widget child;

  @override
  State<RiseIn> createState() => _RiseInState();
}

class _RiseInState extends State<RiseIn> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.play && !noMotion(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (_, child) {
      final v = Curves.easeOut.transform(_c.value);
      return Opacity(
        opacity: widget.from + (1 - widget.from) * v,
        child: Transform.translate(
          offset: Offset(widget.slide * (1 - v), widget.distance * (1 - v)),
          child: child,
        ),
      );
    },
  );
}

/// Marks the tab screens of the bottom bar. A [ScreenFrame] under it pops in
/// when [animate] is on (the person switched tabs, not the first screen).
class TabSwitchScope extends InheritedWidget {
  const TabSwitchScope({
    super.key,
    required this.animate,
    required super.child,
  });
  final bool animate;

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TabSwitchScope>()?.animate ?? false;

  @override
  bool updateShouldNotify(TabSwitchScope old) => false;
}

/// Pops the page in once after a tab switch (Ken, 2026-12-23): it grows from
/// 94% while it fades in. The top bar and the tabs stay still.
class TabPopIn extends StatefulWidget {
  const TabPopIn({super.key, required this.child});
  final Widget child;

  @override
  State<TabPopIn> createState() => _TabPopInState();
}

class _TabPopInState extends State<TabPopIn>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    value: 1,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (TabSwitchScope.of(context) && !noMotion(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (_, child) {
      final v = kPopCurve.transform(_c.value).clamp(0.0, 1.0);
      return Opacity(
        opacity: v,
        child: Transform.scale(scale: .94 + .06 * v, child: child),
      );
    },
  );
}
