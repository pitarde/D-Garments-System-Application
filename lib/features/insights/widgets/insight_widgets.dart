import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/popups.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/auth_controller.dart';
import '../../auth/data/models.dart';
import '../../auth/data/repositories.dart';
import '../../output/widgets/output_widgets.dart';
import '../data/insights_models.dart';

/// The period on screen, kept by the page.
typedef PeriodChoice = ({InsightPeriod period, DayRange range});

PeriodChoice thisWeek(DateTime now) => (
  period: InsightPeriod.thisWeek,
  range: rangeOf(InsightPeriod.thisWeek, now),
);

/// Period: the compact Sort by menu with the three ready-made periods, and
/// the chosen dates under it (GPT's draft, 2026-12-23).
class PeriodPicker extends ConsumerWidget {
  const PeriodPicker({super.key, required this.value, required this.onChanged});
  final PeriodChoice value;
  final ValueChanged<PeriodChoice> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    const first = InsightPeriod.thisWeek;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(l10n.filterPeriod),
        SortMenu<InsightPeriod>(
          all: l10n.periodThisWeek,
          options: [
            (InsightPeriod.lastWeek, l10n.periodLastWeek),
            (InsightPeriod.thisMonth, l10n.periodThisMonth),
          ],
          value: value.period == first ? null : value.period,
          onSelected: (p) => onChanged((
            period: p ?? first,
            range: rangeOf(p ?? first, ref.read(clockProvider)()),
          )),
        ),
        const SizedBox(height: 4),
        Semantics(
          liveRegion: true,
          child: Text(
            rangeText(context, value.range),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: Brand.muted),
          ),
        ),
      ],
    );
  }
}

/// "Mon, Dec 21 – Sun, Dec 27".
String rangeText(BuildContext context, DayRange r) =>
    '${formatDay(context, r.from)} – ${formatDay(context, r.to)}';

/// Soft blue box with a line of information, optionally with a title.
class InfoNote extends StatelessWidget {
  const InfoNote(this.text, {super.key, this.title});
  final String text;
  final String? title;

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF275278);
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: color);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Brand.softBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: title == null
          ? Text(text, style: style)
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, size: 20, color: color),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title!,
                        style: style?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(text, style: style),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

/// White box with a thin line (cards of the redesign).
final whiteBox = BoxDecoration(
  color: Colors.white,
  border: Border.all(color: Brand.line),
  borderRadius: BorderRadius.circular(15),
);

/// Loading, error (plain message + Try again) or the content. The grey shapes
/// show at once and stay at least [LoadedPart.atLeast], so people notice the
/// loading and a fast answer does not flash (Ken, 2026-12-24). Pulling down
/// or a live update keeps the content on screen.
class LoadedPart<T> extends StatefulWidget {
  const LoadedPart({
    super.key,
    required this.value,
    required this.skeleton,
    required this.onRetry,
    required this.builder,
  });
  final AsyncValue<T> value;

  /// Grey shapes like the content, while it loads.
  final Widget skeleton;
  final VoidCallback onRetry;
  final Widget Function(T) builder;

  static const atLeast = Duration(milliseconds: 700);

  @override
  State<LoadedPart<T>> createState() => _LoadedPartState<T>();
}

class _LoadedPartState<T> extends State<LoadedPart<T>> {
  /// Runs while the shapes must stay.
  Timer? _hold;

  static bool _empty(AsyncValue<Object?> v) =>
      v.isLoading && !v.hasValue && !v.hasError;

  void _start() {
    _hold?.cancel();
    _hold = Timer(LoadedPart.atLeast, () {
      if (mounted) setState(() => _hold = null);
    });
  }

  @override
  void initState() {
    super.initState();
    if (_empty(widget.value)) _start();
  }

  @override
  void didUpdateWidget(LoadedPart<T> old) {
    super.didUpdateWidget(old);
    // Another period: its numbers are not there yet.
    if (_empty(widget.value) && !_empty(old.value)) _start();
  }

  @override
  void dispose() {
    _hold?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.value.when(
    skipLoadingOnReload: true,
    data: (v) => _hold == null ? widget.builder(v) : widget.skeleton,
    loading: () => widget.skeleton,
    error: (e, _) {
      final l10n = AppLocalizations.of(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NoticeBox(errorOf(l10n, e), kind: BadgeKind.error),
          TextButton(onPressed: widget.onRetry, child: Text(l10n.retry)),
        ],
      );
    },
  );
}

String errorOf(AppLocalizations l10n, Object e) =>
    errorText(l10n, e is AppException ? e.error : mapError(e).error);

typedef Metric = ({String label, String value, String? note});

/// Headline numbers, two in a row, the same height. [fills] = background
/// colours in order; without one a card is white.
class MetricGrid extends StatelessWidget {
  const MetricGrid(
    this.items, {
    super.key,
    this.fills = const [Brand.softBlue],
  });
  final List<Color> fills;
  final List<Metric> items;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget tile(int i) {
      final m = items[i];
      return Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: i >= fills.length
              ? whiteBox
              : whiteBox.copyWith(
                  color: fills[i],
                  // The same colour, a little darker.
                  border: Border.all(
                    color: Color.lerp(fills[i], Brand.navy, .14)!,
                  ),
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(m.label, style: t.bodySmall?.copyWith(color: Brand.muted)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  m.value,
                  style: t.titleLarge?.copyWith(
                    color: Brand.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (m.note != null)
                Text(m.note!, style: t.bodySmall?.copyWith(color: Brand.muted)),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < items.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [tile(i), const SizedBox(width: 10), tile(i + 1)],
            ),
          ),
        ],
      ],
    );
  }
}

/// One card with a line per item: the first 10, then "See all".
class LineList extends StatefulWidget {
  const LineList({super.key, required this.children});
  final List<Widget> children;

  @override
  State<LineList> createState() => _LineListState();
}

class _LineListState extends State<LineList> {
  static const _first = 10;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = widget.children;
    final shown = _all ? rows : rows.take(_first).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: whiteBox,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, w) in shown.indexed) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    indent: 14,
                    endIndent: 14,
                    color: Brand.line,
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: w,
                ),
              ],
            ],
          ),
        ),
        if (rows.length > _first)
          TextButton(
            onPressed: () => setState(() => _all = !_all),
            child: Text(_all ? l10n.anShowFewer : l10n.anSeeAll(rows.length)),
          ),
      ],
    );
  }
}
