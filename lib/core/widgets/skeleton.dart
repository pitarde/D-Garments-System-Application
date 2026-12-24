import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'popups.dart';

/// Grey shapes in the place of cards that are still loading (Ken's design
/// rules, 2026-12-24), so the page never shows ₱0.00 or "nothing yet" before
/// the data is there. They appear only after 0.3 s, so a fast answer does
/// not flash. Clearly grey, so people notice it is loading (Ken). They stand still with "Remove animations".
class Skeleton extends StatefulWidget {
  const Skeleton({
    super.key,
    required this.heights,
    this.radius = 14,
    this.columns = 1,
    this.gap = 8,
    this.atOnce = false,
  });

  /// One row per height, [gap] apart.
  final List<double> heights;
  final double radius, gap;

  /// Without the 0.3 s wait: for a page that keeps its shapes a moment anyway
  /// (`LoadedPart`: Analytics, Reports).
  final bool atOnce;

  /// Blocks side by side in every row (the number cards: 2).
  final int columns;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with TickerProviderStateMixin {
  late final _appear = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (noMotion(context)) {
      _appear.value = 1;
    } else {
      _appear.forward(from: widget.atOnce ? 2 / 3 : 0);
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _appear.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).loadingLabel,
    child: AnimatedBuilder(
      animation: Listenable.merge([_appear, _pulse]),
      builder: (_, child) => Opacity(
        opacity:
            const Interval(2 / 3, 1).transform(_appear.value) *
            (1 - .35 * Curves.easeInOut.transform(_pulse.value)),
        child: child,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, h) in widget.heights.indexed) ...[
            if (i > 0) SizedBox(height: widget.gap),
            Row(
              children: [
                for (var c = 0; c < widget.columns; c++) ...[
                  if (c > 0) SizedBox(width: widget.gap),
                  Expanded(
                    child: Container(
                      height: h,
                      decoration: BoxDecoration(
                        color: const Color(0xFFC8D1DA),
                        borderRadius: BorderRadius.circular(widget.radius),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    ),
  );
}
