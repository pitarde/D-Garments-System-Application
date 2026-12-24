import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'popups.dart';

/// Width cap for cards, forms and dialogs (screen layout check, point 3).
const double kContentMaxWidth = 420;

/// Standard page layout for every app screen (screen layout check):
/// * portrait: title first, content scrolls, the main button stays at the
///   bottom in the same place on every screen and is PINNED: the keyboard
///   covers it instead of pushing it up (Ken, 2026-12-17); the scrolling
///   content ends at the top of the keyboard so the field being typed in
///   still scrolls into view;
/// * landscape: two panes – title, text and the main button on the left,
///   the content on the right;
/// * content is capped at [kContentMaxWidth].
class ScreenFrame extends StatelessWidget {
  const ScreenFrame({
    super.key,
    required this.title,
    this.subtitle,
    this.header,
    required this.body,
    this.primary,
    this.secondary = const [],
    this.appBar,
    this.bottomNavigationBar,
    this.onRefresh,
    this.redesigned = false,
  });

  /// The 2026-12-22 redesign: bigger title close to its lines, and the
  /// actions float over the page, which scrolls behind them: no strip around
  /// them (Ken, 2026-12-24). The end of the page can scroll above them.
  final bool redesigned;

  final String title;
  final String? subtitle;

  /// Optional block above the title (e.g. the logo).
  final Widget? header;
  final Widget body;

  /// The one filled main button.
  final Widget? primary;

  /// Extra actions under the main button (outlined or text buttons).
  final List<Widget> secondary;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;

  /// Pull down to refresh (Ken, 2026-12-20: screens without real-time
  /// updates, e.g. History and Profile). Null = no pull-down.
  final Future<void> Function()? onRefresh;

  /// Wraps [scroll] so pulling it down calls [onRefresh].
  Widget _pullable(Widget scroll) => onRefresh == null
      ? scroll
      : RefreshIndicator(onRefresh: onRefresh!, child: scroll);

  ScrollPhysics? get _physics =>
      onRefresh == null ? null : const AlwaysScrollableScrollPhysics();

  @override
  Widget build(BuildContext context) {
    final page = context;
    return Scaffold(
      // Keep the buttons in place when the keyboard opens (no jumping up).
      resizeToAvoidBottomInset: false,
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      body: TabPopIn(
        child: SafeArea(
          // The page scrolls to the very bottom; the ends keep the distance.
          bottom: false,
          child: LayoutBuilder(
            builder: (context, c) {
              // The part of the page the keyboard really covers: the tabs
              // under the page are covered first (counting them left an
              // empty strip above the keyboard; Ken, 2026-12-24).
              final mq = MediaQuery.of(page);
              final under =
                  mq.size.height -
                  mq.viewPadding.top -
                  (appBar?.preferredSize.height ?? 0) -
                  c.maxHeight;
              final keyboard = math.max(
                0.0,
                mq.viewInsets.bottom - math.max(0.0, under),
              );
              final landscape = c.maxWidth > c.maxHeight && c.maxWidth >= 560;
              return landscape
                  ? _landscape(context, c, keyboard)
                  : _portrait(context, keyboard);
            },
          ),
        ),
      ),
    );
  }

  Widget _titleBlock(BuildContext context, {bool compact = false}) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (header != null) ...[
          header!,
          SizedBox(height: redesigned ? 4 : (compact ? 8 : 16)),
        ],
        Semantics(
          header: true,
          child: Text(
            title,
            style: (compact ? t.headlineSmall : t.headlineMedium)?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w800,
              // The size of "Hello, ..." (Ken, 2026-12-24; before 33).
              fontSize: redesigned ? 18 : null,
              letterSpacing: redesigned ? -.2 : null,
              height: redesigned ? 1.3 : null,
            ),
          ),
        ),
        if (subtitle != null) ...[
          SizedBox(height: redesigned ? 2 : 6),
          Text(
            subtitle!,
            style: redesigned
                ? t.bodyMedium?.copyWith(color: Brand.muted)
                : t.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }

  Widget? _actions() {
    if (primary == null && secondary.isEmpty) return null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?primary,
        for (final s in secondary) ...[const SizedBox(height: 8), s],
      ],
    );
  }

  Widget _portrait(BuildContext context, double keyboard) {
    final actions = _actions();
    final safe = MediaQuery.paddingOf(context).bottom;
    Widget content(double end) => SingleChildScrollView(
      physics: _physics,
      padding: EdgeInsets.fromLTRB(20, 20, 20, end),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [_titleBlock(context), const SizedBox(height: 20), body],
          ),
        ),
      ),
    );
    return CustomMultiChildLayout(
      delegate: _PinnedActionsLayout(keyboard, floating: redesigned),
      children: [
        LayoutId(
          id: _Slot.body,
          child: LayoutBuilder(
            builder: (context, c) => _pullable(
              content(
                c is _BodyConstraints && c.covered > 0
                    ? c.covered + 4
                    : 16 + (actions == null || redesigned ? safe : 0),
              ),
            ),
          ),
        ),
        if (actions != null)
          LayoutId(
            id: _Slot.actions,
            child: Material(
              // Transparent: a touch beside the button reaches the page.
              type: redesigned
                  ? MaterialType.transparency
                  : MaterialType.canvas,
              elevation: redesigned ? 0 : 2,
              color: redesigned ? null : Theme.of(context).colorScheme.surface,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  (redesigned ? 12 : 16) + safe,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: kContentMaxWidth,
                    ),
                    child: actions,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _landscape(BuildContext context, BoxConstraints c, double keyboard) {
    final actions = _actions();
    final safe = MediaQuery.paddingOf(context).bottom;
    // Ken (M2-21): the pull-down works anywhere on the screen, so the whole
    // two-pane row is one pull area and both panes can be dragged.
    return _pullable(
      Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: c.maxWidth * 0.40,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: _physics,
                    padding: EdgeInsets.fromLTRB(
                      20,
                      16,
                      12,
                      16 + (actions == null ? safe : 0),
                    ),
                    child: _titleBlock(context, compact: true),
                  ),
                ),
                if (actions != null)
                  Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 12, 16 + safe),
                    child: actions,
                  ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: keyboard),
              child: SingleChildScrollView(
                physics: _physics,
                padding: EdgeInsets.fromLTRB(16, 16, 20, 16 + safe),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: kContentMaxWidth,
                    ),
                    child: body,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _Slot { body, actions }

/// Tells the page how much of its bottom the floating actions cover.
class _BodyConstraints extends BoxConstraints {
  _BodyConstraints(super.size, this.covered) : super.tight();
  final double covered;

  @override
  bool operator ==(Object other) =>
      super == other && other is _BodyConstraints && other.covered == covered;

  @override
  int get hashCode => Object.hash(super.hashCode, covered);
}

/// Main button area pinned to the bottom. The scrolling content fills the
/// rest, or with [floating] everything (the actions lie over it), but never
/// reaches under the keyboard.
class _PinnedActionsLayout extends MultiChildLayoutDelegate {
  _PinnedActionsLayout(this.keyboard, {required this.floating});
  final bool floating;
  final double keyboard;

  @override
  void performLayout(Size size) {
    var actionsHeight = 0.0;
    if (hasChild(_Slot.actions)) {
      actionsHeight = layoutChild(
        _Slot.actions,
        BoxConstraints.tightFor(width: size.width),
      ).height;
      positionChild(_Slot.actions, Offset(0, size.height - actionsHeight));
    }
    final bodyHeight = math.max(
      0.0,
      size.height - (floating ? keyboard : math.max(actionsHeight, keyboard)),
    );
    layoutChild(
      _Slot.body,
      _BodyConstraints(
        Size(size.width, bodyHeight),
        floating ? math.max(0.0, actionsHeight - keyboard) : 0,
      ),
    );
    positionChild(_Slot.body, Offset.zero);
  }

  @override
  bool shouldRelayout(_PinnedActionsLayout old) =>
      old.keyboard != keyboard || old.floating != floating;
}
