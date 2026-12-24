import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_art.dart';
import '../../l10n/generated/app_localizations.dart';

/// Get started (GPT's "First Launch" draft and report, 2026-12-22): logo,
/// fabric corners and one action. Shown whenever nobody is logged in (Ken,
/// 2026-12-23).
class FirstLaunchScreen extends StatefulWidget {
  const FirstLaunchScreen({
    super.key,
    required this.onStart,
    this.afterSplash = true,
  });
  final VoidCallback onStart;

  /// False after Log out: no loading screen on top, so no waiting.
  final bool afterSplash;

  /// The loading screen fades out for 0.7 s over this one; the entrance waits
  /// for most of that, or it would play unseen.
  static const handOver = Duration(milliseconds: 500);

  /// Every part has settled this long after the entrance starts.
  static const entrance = Duration(milliseconds: 890);

  @override
  State<FirstLaunchScreen> createState() => _FirstLaunchScreenState();
}

class _FirstLaunchScreenState extends State<FirstLaunchScreen>
    with SingleTickerProviderStateMixin {
  static const _ease = Cubic(.22, 1, .36, 1);
  late final _lead = widget.afterSplash
      ? FirstLaunchScreen.handOver
      : Duration.zero;
  late final _total = _lead + FirstLaunchScreen.entrance;

  late final _c = AnimationController(vsync: this, duration: _total);
  late final _top = _part(60, 580);
  late final _bottom = _part(110, 580);
  late final _brand = _part(125, 610);
  late final _stitch = _part(140, 480, Curves.easeOut);
  late final _button = _part(530, 360);
  bool _started = false;
  bool _focused = false;

  Animation<double> _part(int start, int length, [Curve curve = _ease]) {
    final from = _lead.inMilliseconds + start;
    final total = _total.inMilliseconds;
    return CurvedAnimation(
      parent: _c,
      curve: Interval(from / total, (from + length) / total, curve: curve),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _started = true;
      _c.value = 1;
    } else if (!_started) {
      _started = true;
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Fades [child] in while it moves from [from] to its place.
  Widget _enter(
    Animation<double> a,
    Widget child, {
    Offset from = Offset.zero,
    double scale = 1,
  }) => AnimatedBuilder(
    animation: a,
    child: child,
    builder: (_, child) => Transform.translate(
      offset: from * (1 - a.value),
      child: Transform.scale(
        scale: scale + (1 - scale) * a.value,
        child: Opacity(
          opacity: a.value,
          alwaysIncludeSemantics: true,
          child: child,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    const cluster = RepaintBoundary(
      child: CustomPaint(
        size: FabricClusterPainter.size,
        painter: FabricClusterPainter(),
      ),
    );
    final button = FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: const Size(164, 48),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        elevation: 2,
        shadowColor: const Color(0x40123B5D),
      ),
      onFocusChange: (f) => setState(() => _focused = f),
      onPressed: widget.onStart,
      child: Text(AppLocalizations.of(context).getStarted),
    );

    return DarkStatusIcons(
      child: Scaffold(
        backgroundColor: Brand.cream,
        body: LayoutBuilder(
          builder: (context, c) {
            final low = c.maxHeight < 480; // phone held sideways
            final short = c.maxHeight <= 640;
            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: Stack(
                      children: [
                        const Positioned.fill(
                          child: CustomPaint(painter: _WashPainter()),
                        ),
                        Positioned.fill(
                          child: _enter(
                            _stitch,
                            const CustomPaint(painter: _StitchPainter()),
                          ),
                        ),
                        Positioned(
                          top: -50,
                          left: -90,
                          child: _enter(
                            _top,
                            Transform.rotate(
                              angle: 172 * math.pi / 180,
                              child: Transform.scale(
                                scale: .85,
                                child: cluster,
                              ),
                            ),
                            from: const Offset(-24, -20),
                          ),
                        ),
                        Positioned(
                          bottom: short ? -88 : -47,
                          right: -75,
                          child: _enter(
                            _bottom,
                            Transform.rotate(
                              angle: -10 * math.pi / 180,
                              child: cluster,
                            ),
                            from: const Offset(28, 24),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            24,
                            low ? 16 : 80,
                            24,
                            16,
                          ),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: _enter(
                                _brand,
                                const BrandLockup(
                                  markHeight: 103,
                                  nameWidth: 238,
                                  gap: 18,
                                ),
                                from: const Offset(0, 12),
                                scale: .96,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Shown at once when it gets the keyboard focus.
                      _enter(
                        _focused ? kAlwaysCompleteAnimation : _button,
                        button,
                        from: const Offset(0, 8),
                      ),
                      SizedBox(height: low ? 28 : (short ? 72 : 107)),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WashPainter extends CustomPainter {
  const _WashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    const sand = Color(0x9EF2E8D3);
    FabricArt.wash(canvas, const Rect.fromLTWH(-140, -51, 235, 298), 30, sand);
    FabricArt.wash(
      canvas,
      Rect.fromLTWH(size.width - 183, size.height - 267, 380, 330),
      -35,
      sand,
    );
    FabricArt.wash(
      canvas,
      Rect.fromLTWH(-113, size.height - 271, 260, 325),
      -29,
      const Color(0x68FFFFFF),
    );
  }

  @override
  bool shouldRepaint(_WashPainter oldDelegate) => false;
}

class _StitchPainter extends CustomPainter {
  const _StitchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    const thread = Color(0x7DA87632);
    FabricArt.ring(canvas, const Rect.fromLTWH(28, 38, 157, 128), -31, thread);
    FabricArt.ring(
      canvas,
      Rect.fromLTWH(size.width - 194, size.height - 250, 230, 164),
      25,
      thread,
    );
  }

  @override
  bool shouldRepaint(_StitchPainter oldDelegate) => false;
}
