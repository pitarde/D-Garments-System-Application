import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'popups.dart';

/// A small dot that softly blinks, like a recording light (Ken, 2026-12-24).
/// It stays on, without blinking, with the phone's "Remove animations".
/// All dots on screen blink together. Between two fades nothing is drawn, so
/// it costs almost no battery.
class BlinkingDot extends StatefulWidget {
  const BlinkingDot({super.key, required this.color});
  final Color color;

  static const fade = Duration(milliseconds: 400);
  static const every = Duration(milliseconds: 750);

  @override
  State<BlinkingDot> createState() => _BlinkingDotState();
}

/// The one beat all dots follow; it runs only while a dot is on screen.
abstract final class _Beat {
  static final on = ValueNotifier(true);
  static Timer? _timer;
  static int _dots = 0;

  static void join() {
    if (_dots++ > 0) return;
    _timer = Timer.periodic(BlinkingDot.every, (_) => on.value = !on.value);
  }

  static void leave() {
    if (--_dots > 0) return;
    _timer?.cancel();
    _timer = null;
    on.value = true;
  }
}

class _BlinkingDotState extends State<BlinkingDot> {
  bool _joined = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final blink = !noMotion(context);
    if (blink == _joined) return;
    _joined = blink;
    blink ? _Beat.join() : _Beat.leave();
  }

  @override
  void dispose() {
    if (_joined) _Beat.leave();
    super.dispose();
  }

  Widget _dot(bool on) => AnimatedOpacity(
    opacity: on ? 1 : .15,
    duration: BlinkingDot.fade,
    curve: Curves.easeInOut,
    child: Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
    ),
  );

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: _joined
        ? ValueListenableBuilder(
            valueListenable: _Beat.on,
            builder: (_, on, _) => _dot(on),
          )
        : _dot(true),
  );
}
