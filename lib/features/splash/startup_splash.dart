import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../auth/auth_controller.dart';

/// Opening loading screen (Ken, 2026-12-17), shown once when the app starts,
/// laid out like the KinetixFSL reference Ken sent:
/// 1. Android's own start screen shows only the logo mark, big, in the centre.
/// 2. This screen starts from exactly that picture (no jump), shows the logo
///    alone for 0.2 s, then moves smoothly:
///    - the mark glides up,
///    - "Dina's Garments" fades in under it,
///    - a rounded navy loading bar appears below and fills.
///    Plain white background (Ken removed the decorative rings, 2026-12-17).
/// 3. Once sign-in has been checked it hands over to the app (login or Home)
///    with one smooth 0.7 s cross-fade on white (never black).
/// Logo alone 0.2 s, smooth move ~0.6 s, bar fills; about 1.9 s in all. With
/// "remove animations" on in the phone settings it shows the finished picture
/// without motion for 0.8 s.
class StartupSplash extends ConsumerStatefulWidget {
  const StartupSplash({super.key, required this.child});
  final Widget child;

  /// Mark size on Android's start screen (the largest that fits Android 12's
  /// 192 dp circle) – this screen starts with the same size and place.
  static const markWidth = 130.0;
  static const markHeight = 138.5;

  /// Name width as a share of the screen width, at most [maxNameWidth].
  static const nameScreenShare = 0.66;
  static const maxNameWidth = 360.0;

  /// How long the logo shows alone before the loading screen moves in.
  static const logoHold = Duration(milliseconds: 200);

  /// Completes when the first picture is really on the phone's screen. If the
  /// phone never says so, it goes ahead after 2 s so the app can't get stuck.
  /// Tests replace it (a test has no real screen).
  static Future<void> Function() screenReady = () => Future.any([
    WidgetsBinding.instance.waitUntilFirstFrameRasterized,
    Future<void>.delayed(const Duration(seconds: 2)),
  ]);

  @override
  ConsumerState<StartupSplash> createState() => _StartupSplashState();
}

class _StartupSplashState extends ConsumerState<StartupSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );
  bool _animationDone = false;
  bool _finished = false; // never shows again after the first time

  @override
  void initState() {
    super.initState();
    // Once the first picture is really on the phone's screen (Android's start
    // screen has gone), show the logo alone for 0.2 s, then move smoothly
    // into the loading screen (Ken, 2026-12-17).
    StartupSplash.screenReady()
        .then((_) => Future<void>.delayed(StartupSplash.logoHold))
        .then((_) => _start());
  }

  void _start() {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      // No motion: show the finished picture for a moment instead.
      _c.value = 1;
      Future<void>.delayed(const Duration(milliseconds: 800), () {
        _animationDone = true;
        _maybeFinish();
      });
    } else {
      _c.forward().whenComplete(() {
        _animationDone = true;
        _maybeFinish();
      });
    }
  }

  void _maybeFinish() {
    if (!mounted || _finished || !_animationDone) return;
    if (ref.read(authControllerProvider) is AuthLoading) return;
    setState(() => _finished = true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Finish as soon as sign-in has been checked (after the animation).
    ref.listen(authControllerProvider, (_, _) => _maybeFinish());
    final waiting = _animationDone && !_finished;

    // Splash -> login/Home (Ken, 2026-12-17): one smooth cross-fade (fade
    // only, no slide) on a white background – the app fades in over the
    // loading screen while the loading screen fades out underneath. (The earlier two-step version left
    // both screens see-through at once, and the black behind the app showed.)
    // No motion when "remove animations" is on.
    final still = MediaQuery.disableAnimationsOf(context);
    return ColoredBox(
      color: Colors.white,
      child: AnimatedSwitcher(
        duration: Duration(milliseconds: still ? 1 : 700),
        switchInCurve: Curves.easeInOut,
        switchOutCurve: Curves.easeInOut,
        // The arriving screen is drawn on top of the leaving one.
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.center,
          children: [...previous, ?current],
        ),
        // Fade only – no slide (Ken, 2026-12-17).
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: _finished
            ? KeyedSubtree(key: const ValueKey('app'), child: widget.child)
            : _SplashView(
                key: _splashKey,
                animation: _c,
                stillChecking: waiting,
              ),
      ),
    );
  }
}

const _splashKey = ValueKey('splash-view');

class _SplashView extends StatelessWidget {
  const _SplashView({
    super.key,
    required this.animation,
    required this.stillChecking,
  });
  final Animation<double> animation;

  /// The animation is over but sign-in is still being checked.
  final bool stillChecking;

  @override
  Widget build(BuildContext context) {
    Animation<double> part(double from, double to, Curve curve) =>
        CurvedAnimation(
          parent: animation,
          curve: Interval(from, to, curve: curve),
        );
    // Smooth move into the loading screen (Ken, 2026-12-17): the mark glides
    // up and the name fades in over ~0.6 s, then the bar appears and fills.
    final rise = part(0.0, 0.35, Curves.easeInOutCubic);
    final nameIn = part(0.10, 0.45, Curves.easeOutCubic);
    final barIn = part(0.30, 0.42, Curves.easeOut);
    final fill = part(0.35, 1.0, Curves.easeInOut);

    return Scaffold(
      key: const ValueKey('startup-splash'),
      backgroundColor: Colors.white,
      body: Semantics(
        label: "Dina's Garments",
        child: LayoutBuilder(
          builder: (context, c) {
            final size = Size(c.maxWidth, c.maxHeight);
            const mw = StartupSplash.markWidth, mh = StartupSplash.markHeight;
            final nameW = math.min(
              size.width * StartupSplash.nameScreenShare,
              StartupSplash.maxNameWidth,
            );
            final nameH = nameW * 134 / 1258; // logo_name.png ratio
            final barW = math.min(nameW * 0.9, 300.0);
            const barH = 10.0, gapName = 22.0, gapBar = 56.0;
            // When finished, mark + name + bar are centred together.
            final lift = (gapName + nameH + gapBar + barH) / 2;

            return AnimatedBuilder(
              animation: animation,
              builder: (context, _) {
                final up = lift * rise.value;
                final markTop = size.height / 2 - mh / 2 - up;
                final nameTop =
                    markTop + mh + gapName + 12 * (1 - nameIn.value);
                final barTop = markTop + mh + gapName + nameH + gapBar;
                return Stack(
                  children: [
                    // 1. The mark: starts exactly where Android showed it.
                    Positioned(
                      left: (size.width - mw) / 2,
                      top: markTop,
                      width: mw,
                      height: mh,
                      child: Image.asset('assets/images/logo_mark.png'),
                    ),
                    // 2. The name under the mark.
                    Positioned(
                      left: (size.width - nameW) / 2,
                      top: nameTop,
                      width: nameW,
                      child: Opacity(
                        opacity: nameIn.value,
                        child: Image.asset('assets/images/logo_name.png'),
                      ),
                    ),
                    // 3. The loading bar.
                    Positioned(
                      left: (size.width - barW) / 2,
                      top: barTop,
                      width: barW,
                      height: barH,
                      child: Opacity(
                        opacity: barIn.value,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(barH / 2),
                          child: LinearProgressIndicator(
                            key: const ValueKey('startup-loading-bar'),
                            // Fills with the animation; if sign-in is still
                            // being checked after that, it keeps moving.
                            value: stillChecking ? null : fill.value,
                            minHeight: barH,
                            color: Brand.navy,
                            backgroundColor: const Color(0xFFE4E9F0),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
