import 'package:material_ui/material_ui.dart';

/// Takes the cursor out of a text box (Ken, 2026-12-24), for every text box
/// of the app:
/// * a tap outside it closes the keyboard and the cursor goes away (going
///   straight to another text box keeps the keyboard open);
/// * the phone's Back closes the keyboard, and the cursor goes with it.
///   Android closes it without telling the app, so this watches its height.
class KeyboardCloser extends StatefulWidget {
  const KeyboardCloser({super.key, required this.child});
  final Widget child;

  @override
  State<KeyboardCloser> createState() => _KeyboardCloserState();
}

class _KeyboardCloserState extends State<KeyboardCloser>
    with WidgetsBindingObserver {
  double _height = 0;

  /// Time since the cursor moved to another box. Some phones close and open
  /// the keyboard again between a normal and a password box: that is not Back.
  final _moved = Stopwatch()..start();

  void _focusMoved() => _moved.reset();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    FocusManager.instance.addListener(_focusMoved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _height = View.of(context).viewInsets.bottom;
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_focusMoved);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final before = _height;
    _height = View.of(context).viewInsets.bottom;
    if (before == 0 || _height > 0) return;
    if (_moved.elapsedMilliseconds < 600) return;
    final focus = FocusManager.instance.primaryFocus;
    if (focus?.context?.findAncestorWidgetOfExactType<EditableText>() != null) {
      focus!.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) => Actions(
    actions: {
      EditableTextTapOutsideIntent:
          CallbackAction<EditableTextTapOutsideIntent>(
            onInvoke: (intent) {
              intent.focusNode.unfocus();
              return null;
            },
          ),
    },
    child: widget.child,
  );
}
