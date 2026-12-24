import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/popups.dart';

/// A round axis end at or above [v] (1, 2, 2.5, 5 × 10ⁿ).
double niceMax(double v) {
  if (v <= 0) return 1;
  final p = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
  return [1, 2, 2.5, 5, 10].map((k) => k * p).firstWhere((x) => x >= v);
}

/// [label] and [text] show above the chart when the bar is chosen, [short]
/// under it. [empty] = nothing was recorded (a thin grey line).
typedef ChartBar = ({
  String label,
  String short,
  double value,
  String text,
  bool empty,
});

/// Bars over time in teal, the chosen one navy; its date and value are always
/// readable above the chart. It starts on the first bar with output. The bars
/// grow when the page opens and when [measure] changes.
class OutputChart extends StatefulWidget {
  const OutputChart({
    super.key,
    required this.bars,
    required this.axis,
    required this.measure,
    required this.label,
  });
  final List<ChartBar> bars;
  final String Function(double) axis;

  /// What the bars show (value or pieces).
  final Object measure;

  /// For screen readers: "Output per day".
  final String label;

  @override
  State<OutputChart> createState() => _OutputChartState();
}

class _OutputChartState extends State<OutputChart> {
  late int _on = math.max(0, widget.bars.indexWhere((b) => !b.empty));

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final small = t.labelSmall?.copyWith(color: Brand.muted);
    final bars = widget.bars;
    final top = niceMax(bars.fold(0.0, (m, b) => math.max(m, b.value)));
    final chosen = math.min(_on, bars.length - 1);
    final on = bars[chosen];
    final readout = t.bodyMedium?.copyWith(color: Brand.navy);
    const height = 120.0;
    const axisWidth = 40.0;

    Widget bar(int i, double grown) {
      final b = bars[i];
      final selected = i == chosen;
      return Semantics(
        button: true,
        selected: selected,
        label: '${b.label}: ${b.text}',
        excludeSemantics: true,
        onTap: () => setState(() => _on = i),
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: () => setState(() => _on = i),
          child: Ink(
            decoration: BoxDecoration(
              color: selected ? Brand.navy.withValues(alpha: .04) : null,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: height + 6,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      widthFactor: .72,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 36),
                        height: b.empty
                            ? 2
                            : math.max(2, height * b.value / top * grown),
                        decoration: BoxDecoration(
                          color: b.empty
                              ? const Color(0xFFCBD7E2)
                              : selected
                              ? Brand.navy
                              : Brand.teal,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(b.empty ? 0 : 5),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  b.short,
                  maxLines: 1,
                  softWrap: false,
                  style: selected
                      ? small?.copyWith(
                          color: Brand.navy,
                          fontWeight: FontWeight.w800,
                        )
                      : small,
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
            decoration: BoxDecoration(
              color: Brand.softBlue,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Row(
              children: [
                Expanded(child: Text(on.label, style: readout)),
                const SizedBox(width: 8),
                Text(
                  on.text,
                  style: readout?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            for (final p in const [1.0, 0.5, 0.0]) ...[
              Positioned(
                left: axisWidth,
                right: 0,
                top: 6 + height * (1 - p) - (p == 0 ? 1 : 0),
                child: Container(height: 1, color: Brand.line),
              ),
              Positioned(
                left: 0,
                width: axisWidth - 6,
                top: 6 + height * (1 - p) - (p == 0 ? 12 : 8),
                child: ExcludeSemantics(
                  child: Text(
                    widget.axis(top * p),
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    softWrap: false,
                    style: small,
                  ),
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.only(left: axisWidth),
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                label: widget.label,
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(widget.measure),
                  tween: Tween(begin: 0, end: 1),
                  duration: noMotion(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  builder: (context, grown, _) => Material(
                    type: MaterialType.transparency,
                    child: Row(
                      children: [
                        for (var i = 0; i < bars.length; i++)
                          Expanded(child: bar(i, grown)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
