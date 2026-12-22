import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/connection/connection.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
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

/// Period choice: ready-made periods, or two dates from the calendar.
class PeriodPicker extends ConsumerWidget {
  const PeriodPicker({super.key, required this.value, required this.onChanged});
  final PeriodChoice value;
  final ValueChanged<PeriodChoice> onChanged;

  Future<void> _pickDates(BuildContext context, WidgetRef ref) async {
    final now = ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final r = value.range;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: today,
      initialDateRange: DateTimeRange(
        start: r.from,
        end: r.to.isAfter(today) ? today : r.to,
      ),
    );
    if (picked == null) return;
    if (picked.end.difference(picked.start).inDays >= 366) {
      ref.read(toastProvider.notifier).show((l10n) => l10n.periodTooLong);
      return;
    }
    onChanged((
      period: InsightPeriod.custom,
      range: (from: picked.start, to: picked.end),
    ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final custom = value.period == InsightPeriod.custom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppDropdown<InsightPeriod>(
          label: l10n.filterPeriod,
          value: value.period,
          options: [
            (InsightPeriod.thisWeek, l10n.periodThisWeek),
            (InsightPeriod.lastWeek, l10n.periodLastWeek),
            (InsightPeriod.thisMonth, l10n.periodThisMonth),
            (InsightPeriod.last30, l10n.periodLast30),
            (InsightPeriod.custom, l10n.periodCustom),
          ],
          onChanged: (p) {
            if (p == null) return;
            if (p == InsightPeriod.custom) {
              _pickDates(context, ref);
              return;
            }
            onChanged((
              period: p,
              range: rangeOf(p, ref.read(clockProvider)()),
            ));
          },
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                '${formatDay(context, value.range.from)} – '
                '${formatDay(context, value.range.to)}',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Brand.muted),
              ),
            ),
            if (custom)
              TextButton(
                onPressed: () => _pickDates(context, ref),
                child: Text(l10n.periodCustom),
              ),
          ],
        ),
      ],
    );
  }
}

/// Loading, error (plain message + Try again) or the content.
class LoadedPart<T> extends StatelessWidget {
  const LoadedPart({
    super.key,
    required this.value,
    required this.label,
    required this.onRetry,
    required this.builder,
  });
  final AsyncValue<T> value;
  final String label;
  final VoidCallback onRetry;
  final Widget Function(T) builder;

  @override
  Widget build(BuildContext context) => value.when(
    skipLoadingOnReload: true,
    data: builder,
    loading: () => SizedBox(
      height: 160,
      child: Center(child: CircularProgressIndicator(semanticsLabel: label)),
    ),
    error: (e, _) {
      final l10n = AppLocalizations.of(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NoticeBox(errorOf(l10n, e), kind: BadgeKind.error),
          TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      );
    },
  );
}

String errorOf(AppLocalizations l10n, Object e) =>
    errorText(l10n, e is AppException ? e.error : mapError(e).error);

typedef Metric = ({String label, String value, String? note});

/// Headline numbers, two in a row, all the same height.
class MetricGrid extends StatelessWidget {
  const MetricGrid(this.items, {super.key});
  final List<Metric> items;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget tile(Metric m) => Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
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
      ),
    );
    return Column(
      children: [
        for (var i = 0; i < items.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                tile(items[i]),
                const SizedBox(width: 10),
                tile(items[i + 1]),
              ],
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
        Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, w) in shown.indexed) ...[
                if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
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
