import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_theme.dart';
import 'brand_art.dart';
import 'common.dart';
import 'screen_frame.dart';

/// Page layout of Log in, Sign up and Reset password (redesign 2026-12-22):
/// a cream header with the logo and fabric, and a rounded panel with the
/// title and the form.
/// * Portrait: the actions follow the form like in the draft; when the form is
///   longer than the screen they are PINNED to the bottom. The keyboard covers
///   them and never pushes them up (Ken's button rule, 2026-12-17).
/// * Landscape: logo, title and actions on the left, the form on the right.
class AuthFrame extends StatefulWidget {
  const AuthFrame({
    super.key,
    required this.title,
    this.subtitle,
    required this.body,
    this.primary,
    this.secondary = const [],
    this.showBack = false,
    this.shortHeader = false,
  });
  final String title;
  final String? subtitle;
  final Widget body;

  /// The main button. Null when [body] has its own (Log in).
  final Widget? primary;
  final List<Widget> secondary;
  final bool showBack;

  /// A lower header in portrait, for a long form that must fit a small phone.
  final bool shortHeader;

  @override
  State<AuthFrame> createState() => _AuthFrameState();
}

class _AuthFrameState extends State<AuthFrame> {
  static const _heroHeight = 220.0;
  static const _shortHeroHeight = 122.0;
  static const _overlap = 14.0;
  final _place = _ActionsPlace();

  static ThemeData _theme(ThemeData base) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c, width: w),
    );
    return base.copyWith(
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        prefixIconColor: Brand.muted,
        suffixIconColor: Brand.muted,
        labelStyle: const TextStyle(color: Brand.muted),
        border: border(Brand.line),
        enabledBorder: border(Brand.line),
        focusedBorder: border(Brand.teal, 2),
        errorBorder: border(Brand.error),
        focusedErrorBorder: border(Brand.error, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _intro(BuildContext context, {bool compact = false}) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            widget.title,
            textAlign: TextAlign.center,
            style: t.headlineMedium?.copyWith(
              color: Brand.navy,
              fontSize: compact ? 22 : null,
              fontWeight: FontWeight.w800,
              letterSpacing: -.8,
              height: 1.15,
            ),
          ),
        ),
        if (widget.subtitle case final subtitle?) ...[
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: t.bodyMedium?.copyWith(color: Brand.muted),
          ),
        ],
      ],
    );
  }

  Widget? _actions() => widget.primary == null
      ? null
      : Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            widget.primary!,
            for (final s in widget.secondary) ...[const SizedBox(height: 4), s],
          ],
        );

  static Widget _capped(Widget child) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
      child: child,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _theme(Theme.of(context)),
      child: DarkStatusIcons(
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: LayoutBuilder(
            builder: (context, c) =>
                c.maxWidth > c.maxHeight && c.maxWidth >= 560
                ? _landscape(context, c)
                : _portrait(context),
          ),
        ),
      ),
    );
  }

  Widget _portrait(BuildContext context) {
    final mq = MediaQuery.of(context);
    final actions = _actions();
    final hero =
        (widget.shortHeader ? _shortHeroHeight : _heroHeight) + mq.padding.top;
    // viewPadding: stays the same while the keyboard is open (no jump).
    final bottom = 16 + mq.viewPadding.bottom;
    return CustomMultiChildLayout(
      delegate: _AuthLayout(mq.viewInsets.bottom, _place),
      children: [
        LayoutId(
          id: _Slot.body,
          child: SingleChildScrollView(
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: hero,
                  child: _Hero(
                    showBack: widget.showBack,
                    topInset: mq.padding.top,
                    compact: widget.shortHeader,
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(top: hero - _overlap),
                  padding: EdgeInsets.fromLTRB(
                    23,
                    23,
                    23,
                    actions == null ? bottom : 8,
                  ),
                  decoration: const BoxDecoration(
                    color: Brand.background,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: _capped(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _intro(context),
                        const SizedBox(height: 20),
                        widget.body,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (actions != null)
          LayoutId(
            id: _Slot.actions,
            child: ColoredBox(
              color: Brand.background,
              child: Padding(
                padding: EdgeInsets.fromLTRB(23, 8, 23, bottom - 8),
                child: _capped(actions),
              ),
            ),
          ),
      ],
    );
  }

  Widget _landscape(BuildContext context, BoxConstraints c) {
    final mq = MediaQuery.of(context);
    final pad = mq.padding;
    final actions = _actions();
    final leftWidth = (c.maxWidth - pad.horizontal) * .40 + pad.left;
    final bottom = 16 + mq.viewPadding.bottom;
    final hero = _Hero(
      showBack: widget.showBack,
      topInset: pad.top,
      leftInset: pad.left,
      compact: actions != null,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: leftWidth,
          child: actions == null
              ? hero
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: 112 + pad.top, child: hero),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(16 + pad.left, 14, 16, 8),
                        child: _intro(context, compact: true),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        16 + pad.left,
                        0,
                        16,
                        bottom - 8,
                      ),
                      child: actions,
                    ),
                  ],
                ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                20 + pad.top,
                20 + pad.right,
                bottom,
              ),
              child: _capped(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (actions == null) ...[
                      _intro(context),
                      const SizedBox(height: 20),
                    ],
                    widget.body,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.showBack,
    required this.topInset,
    this.leftInset = 0,
    this.compact = false,
  });
  final bool showBack;
  final double topInset, leftInset;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: ExcludeSemantics(
            child: RepaintBoundary(
              child: CustomPaint(painter: HeroArtPainter()),
            ),
          ),
        ),
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.only(
              top: topInset,
              left: leftInset,
              bottom: compact ? 12 : 34,
            ),
            child: Center(
              child: BrandLockup(
                markHeight: compact ? 50 : 69,
                nameWidth: compact ? 116 : 164,
                gap: compact ? 6 : 9,
              ),
            ),
          ),
        ),
        Positioned(
          top: topInset + (compact ? 6 : 13),
          left: leftInset + (compact ? 6 : 15),
          right: compact ? 6 : 15,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (showBack)
                _Circle(
                  child: IconButton(
                    tooltip: AppLocalizations.of(context).back,
                    icon: const Icon(Icons.chevron_left, color: Brand.muted),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                )
              else
                const SizedBox.shrink(),
              const _Circle(child: LanguageSwitch(color: Brand.muted)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 48,
    child: Material(
      color: const Color(0xAAFFFFFF),
      shape: const CircleBorder(side: BorderSide(color: Color(0x18123B5D))),
      clipBehavior: Clip.antiAlias,
      child: child,
    ),
  );
}

enum _Slot { body, actions }

/// Where the actions were before the keyboard opened.
class _ActionsPlace {
  double top = 0;
}

/// Actions right under the content, or pinned to the bottom when the content
/// is longer than the screen. With the keyboard open the content ends at the
/// keyboard, and the actions keep their place.
class _AuthLayout extends MultiChildLayoutDelegate {
  _AuthLayout(this.keyboard, this.place);
  final double keyboard;
  final _ActionsPlace place;

  @override
  void performLayout(Size size) {
    var actionsHeight = 0.0;
    if (hasChild(_Slot.actions)) {
      actionsHeight = layoutChild(
        _Slot.actions,
        BoxConstraints.tightFor(width: size.width),
      ).height;
    }
    final maxBody = math.max(
      0.0,
      size.height - math.max(actionsHeight, keyboard),
    );
    final body = layoutChild(
      _Slot.body,
      BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        maxHeight: maxBody,
      ),
    ).height;
    positionChild(_Slot.body, Offset.zero);
    if (!hasChild(_Slot.actions)) return;
    final cutByKeyboard = keyboard > 0 && body >= maxBody - .5;
    if (!cutByKeyboard) place.top = body;
    positionChild(
      _Slot.actions,
      Offset(
        0,
        math.min(math.max(place.top, body), size.height - actionsHeight),
      ),
    );
  }

  @override
  bool shouldRelayout(_AuthLayout old) => old.keyboard != keyboard;
}
