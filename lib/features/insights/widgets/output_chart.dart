import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

/// A round axis end at or above [v] (1, 2, 2.5, 5 × 10ⁿ).
double niceMax(double v) {
  if (v <= 0) return 1;
  final p = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
  return [1, 2, 2.5, 5, 10].map((k) => k * p).firstWhere((x) => x >= v);
}

typedef ChartBar = ({String label, String short, double value});

/// Bars over time in one colour. Tap (or slide over) a bar: its date and
/// value show above the chart, in space that is always there. Screen readers
/// read every bar.
class OutputChart extends StatefulWidget {
  const OutputChart({
    super.key,
    required this.bars,
    required this.format,
    required this.axis,
    required this.hint,
  });
  final List<ChartBar> bars;
  final String Function(double) format;
  final String Function(double) axis;
  final String hint;

  @override
  State<OutputChart> createState() => _OutputChartState();
}

class _OutputChartState extends State<OutputChart> {
  int? _on;

  @override
  void didUpdateWidget(OutputChart old) {
    super.didUpdateWidget(old);
    if (old.bars.length != widget.bars.length) _on = null;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final small = t.labelSmall?.copyWith(color: Brand.muted);
    final bars = widget.bars;
    final top = niceMax(bars.fold(0.0, (m, b) => math.max(m, b.value)));
    final step = math.max(1, (bars.length / 5).ceil());
    final on = _on == null ? null : bars[_on!];
    const height = 140.0;
    const axisWidth = 46.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          on == null ? widget.hint : '${on.label}: ${widget.format(on.value)}',
          style: on == null
              ? t.bodySmall?.copyWith(color: Brand.muted)
              : t.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final p in const [1.0, 0.5, 0.0]) ...[
                Positioned(
                  left: axisWidth,
                  right: 0,
                  top: height * (1 - p),
                  child: Container(height: 1, color: const Color(0xFFE6ECF0)),
                ),
                Positioned(
                  left: 0,
                  width: axisWidth - 6,
                  top: height * (1 - p) - 8,
                  child: ExcludeSemantics(
                    child: Text(
                      widget.axis(top * p),
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      style: small,
                    ),
                  ),
                ),
              ],
              Positioned.fill(
                left: axisWidth,
                child: LayoutBuilder(
                  builder: (context, c) {
                    void pick(Offset o) {
                      final i = (o.dx / c.maxWidth * bars.length).floor();
                      setState(() => _on = i.clamp(0, bars.length - 1));
                    }

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (d) => pick(d.localPosition),
                      onHorizontalDragUpdate: (d) => pick(d.localPosition),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (i, b) in bars.indexed)
                            Expanded(
                              child: Semantics(
                                label: '${b.label}: ${widget.format(b.value)}',
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: FractionallySizedBox(
                                    widthFactor: 0.7,
                                    child: Container(
                                      constraints: const BoxConstraints(
                                        maxWidth: 24,
                                      ),
                                      height: height * b.value / top,
                                      decoration: BoxDecoration(
                                        color: _on == i
                                            ? Brand.navy
                                            : Brand.teal,
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(4),
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(left: axisWidth),
            child: SizedBox(
              height: 18,
              child: LayoutBuilder(
                builder: (context, c) {
                  final w = c.maxWidth / bars.length;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (var i = 0; i < bars.length; i += step)
                        Positioned(
                          left: (w * (i + 0.5) - 26).clamp(
                            0.0,
                            math.max(0.0, c.maxWidth - 52),
                          ),
                          width: 52,
                          child: Text(
                            bars[i].short,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: small,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
