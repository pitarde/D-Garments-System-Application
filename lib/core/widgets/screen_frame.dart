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
    this.actionsBar = false,
  });

  /// Redesign: the actions sit on a white bar with a line on top (Profile).
  final bool actionsBar;

  /// The 2026-12-22 redesign (all employee screens): bigger title close to
  /// its lines, and actions on the page colour instead of a white bar.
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
    return Scaffold(
      // Keep the buttons in place when the keyboard opens (no jumping up).
      resizeToAvoidBottomInset: false,
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      body: TabPopIn(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              final landscape = c.maxWidth > c.maxHeight && c.maxWidth >= 560;
              return landscape ? _landscape(context, c) : _portrait(context);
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
              fontSize: redesigned && !compact ? 33 : null,
              letterSpacing: redesigned ? -1.2 : null,
              height: redesigned ? 1.15 : null,
            ),
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: redesigned
                ? t.bodyLarge?.copyWith(color: Brand.muted, fontSize: 17)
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

  Widget _portrait(BuildContext context) {
    final actions = _actions();
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final content = SingleChildScrollView(
      physics: _physics,
      padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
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
      delegate: _PinnedActionsLayout(keyboard),
      children: [
        LayoutId(id: _Slot.body, child: _pullable(content)),
        if (actions != null)
          LayoutId(
            id: _Slot.actions,
            child: Material(
              elevation: redesigned ? 0 : 2,
              shape: actionsBar
                  ? const Border(top: BorderSide(color: Brand.line))
                  : null,
              color: redesigned && !actionsBar
                  ? Brand.background
                  : Theme.of(context).colorScheme.surface,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, redesigned ? 12 : 16),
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

  Widget _landscape(BuildContext context, BoxConstraints c) {
    final actions = _actions();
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
                    padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
                    child: _titleBlock(context, compact: true),
                  ),
                ),
                if (actions != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 12, 16),
                    child: actions,
                  ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: SingleChildScrollView(
                physics: _physics,
                padding: EdgeInsets.fromLTRB(16, 16, 20, 16),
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

/// Main button area pinned to the bottom; the scrolling content fills the
/// rest, but never reaches under the keyboard.
class _PinnedActionsLayout extends MultiChildLayoutDelegate {
  _PinnedActionsLayout(this.keyboard);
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
      size.height - math.max(actionsHeight, keyboard),
    );
    layoutChild(_Slot.body, BoxConstraints.tight(Size(size.width, bodyHeight)));
    positionChild(_Slot.body, Offset.zero);
  }

  @override
  bool shouldRelayout(_PinnedActionsLayout old) => old.keyboard != keyboard;
}
