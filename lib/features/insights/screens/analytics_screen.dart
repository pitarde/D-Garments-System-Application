import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand_bar.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/popups.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/auth_controller.dart';
import '../../output/widgets/output_widgets.dart';
import '../data/insights_models.dart';
import '../data/insights_repository.dart';
import '../data/report_files.dart';
import '../widgets/insight_widgets.dart';
import '../widgets/output_chart.dart';
import '../widgets/style_popup.dart';
import 'reports_screen.dart';

/// Module 5 – Dina's production dashboard (Ken, 2026-12-22), read only:
/// what happened, what to do, what may come next and why. Ken's portal
/// shows the same numbers plus his own record checks.
class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({
    super.key,
    required this.navigationBar,
    required this.onOpenRequests,
  });
  final Widget navigationBar;
  final VoidCallback onOpenRequests;

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  late PeriodChoice _period = thisWeek(ref.read(clockProvider)());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = analyticsProvider((
      userId: ref.watch(signedInUserIdProvider),
      range: _period.range,
    ));
    // M4-09: an open Styles pop-up never stays for the next account.
    ref.listen(signedInUserIdProvider, (_, _) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    });
    return ScreenFrame(
      redesigned: true,
      appBar: BrandBar(
        action: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 11),
            foregroundColor: Brand.navy,
            side: const BorderSide(color: Brand.line),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            tapTargetSize: MaterialTapTargetSize.padded,
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          // Reports starts with the period chosen here; what is changed
          // there stays there.
          onPressed: () =>
              openFullPage<void>(context, ReportsScreen(period: _period)),
          icon: const Icon(Icons.summarize_outlined, size: 20),
          label: Text(l10n.navReports),
        ),
      ),
      bottomNavigationBar: widget.navigationBar,
      onRefresh: () async {
        ref.invalidate(data);
        try {
          await ref.read(data.future);
        } catch (_) {
          // The page shows the message and Try again.
        }
      },
      title: l10n.analyticsTitle,
      subtitle: l10n.analyticsSubtitle,
      body: Theme(
        data: redesignTheme(Theme.of(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PeriodPicker(
              value: _period,
              onChanged: (p) => setState(() => _period = p),
            ),
            const SizedBox(height: 12),
            LoadedPart(
              value: ref.watch(data),
              skeleton: const _LoadingDashboard(),
              onRetry: () => ref.invalidate(data),
              builder: (a) => _Dashboard(
                key: ValueKey(_period.range),
                a: a,
                range: _period.range,
                onOpenRequests: widget.onOpenRequests,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The page while its numbers load: the real headings with grey shapes.
class _LoadingDashboard extends StatelessWidget {
  const _LoadingDashboard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Skeleton(
          heights: [82, 82],
          columns: 2,
          radius: 15,
          gap: 10,
          atOnce: true,
        ),
        for (final (title, heights) in [
          (l10n.anDo, const [56.0, 56.0]),
          (l10n.anHappened, const [260.0]),
          (l10n.anNextWeek, const [110.0]),
          (l10n.anWhy, const [110.0]),
        ]) ...[
          const SizedBox(height: 24),
          SectionHeading(title),
          const SizedBox(height: 8),
          Skeleton(heights: heights, radius: 15, atOnce: true),
        ],
      ],
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({
    super.key,
    required this.a,
    required this.range,
    required this.onOpenRequests,
  });
  final Analytics a;
  final DayRange range;
  final VoidCallback onOpenRequests;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Brand.muted);
    String versus(num now, num before) => switch (changePct(now, before)) {
      null => l10n.anNoPrevious,
      0 => l10n.anSame,
      final p when p > 0 => l10n.anMore(p),
      final p => l10n.anLess(-p),
    };
    const gap = SizedBox(height: 24);
    final compared = a.previous.pieces > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MetricGrid(
          [
            (
              label: l10n.anWorkValue,
              value: formatPeso(a.now.amount),
              note: versus(a.now.amount, a.previous.amount),
            ),
            (
              label: l10n.colPieces,
              value: wholeText(a.now.pieces),
              note: versus(a.now.pieces, a.previous.pieces),
            ),
            (
              label: l10n.anWorkDays,
              value: wholeText(a.now.workerDays),
              note: l10n.anWorkersCount(a.now.workers),
            ),
            (
              label: l10n.anUnpaidNow,
              value: formatPeso(a.unpaidNow),
              note: l10n.anPaidPeriod(formatPeso(a.paid)),
            ),
          ],
          fills: const [
            Brand.softBlue, // value of work
            Brand.softTeal, // pieces
            Color(0xFFFFF3D6), // work days: light gold
            Color(0xFFFFE9DF), // not paid yet: peach, like "waiting"
          ],
        ),
        if (compared || a.now.unpriced > 0) ...[
          const SizedBox(height: 8),
          Text(
            [
              if (compared)
                l10n.anComparedWith(
                  formatDay(context, a.previousFrom),
                  formatDay(context, a.previousTo),
                ),
              if (a.now.unpriced > 0) l10n.anUnpricedNote(a.now.unpriced),
            ].join(' '),
            style: small,
          ),
        ],
        gap,
        SectionHeading(l10n.anDo),
        const SizedBox(height: 8),
        _Suggestions(items: a.suggestions, onOpenRequests: onOpenRequests),
        gap,
        SectionHeading(l10n.anHappened),
        const SizedBox(height: 8),
        _Happened(a: a),
        gap,
        SectionHeading(l10n.anNextWeek),
        const SizedBox(height: 8),
        _NextWeek(f: a.forecast),
        gap,
        SectionHeading(l10n.anWhy),
        const SizedBox(height: 8),
        _Why(a: a),
        gap,
        SectionHeading(l10n.anEmployees),
        const SizedBox(height: 4),
        Text(l10n.anLowRule, style: small),
        const SizedBox(height: 8),
        if (a.employees.isEmpty)
          InfoNote(l10n.anNoWork)
        else
          LineList(children: [for (final e in a.employees) _EmployeeLine(e)]),
        gap,
        SectionHeading(l10n.anStyles),
        const SizedBox(height: 8),
        if (a.styles.isEmpty) InfoNote(l10n.pickerNoStyles),
        for (final (i, x) in a.styles.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          StyleCard(style: x, operations: a.operationsOf(x.name), range: range),
        ],
      ],
    );
  }
}

/// Descriptive: value or pieces per day (per week in a month).
class _Happened extends StatefulWidget {
  const _Happened({required this.a});
  final Analytics a;

  @override
  State<_Happened> createState() => _HappenedState();
}

class _HappenedState extends State<_Happened> {
  bool _pieces = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final a = widget.a;
    final month = DateFormat.MMMd(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final axis = NumberFormat.compact(locale: 'en');
    String days(InsightBar b, String from) =>
        b.to == b.date ? from : '$from–${b.to.day}';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: whiteBox,
      child: a.bars.every((b) => b.pieces == 0)
          ? Text(l10n.anNoOutput)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  label: l10n.anMeasure,
                  container: true,
                  child: ChoiceSwitch<bool>(
                    options: [
                      (false, l10n.anWorkValue),
                      (true, l10n.colPieces),
                    ],
                    value: _pieces,
                    onChanged: (p) => setState(() => _pieces = p),
                  ),
                ),
                const SizedBox(height: 8),
                OutputChart(
                  measure: _pieces,
                  label: a.weekly ? l10n.anPerWeek : l10n.anPerDay,
                  axis: (v) => _pieces ? axis.format(v) : '₱${axis.format(v)}',
                  bars: [
                    for (final b in a.bars)
                      (
                        label: days(b, month.format(b.date)),
                        short: days(b, '${b.date.day}'),
                        value: _pieces ? b.pieces : b.amount,
                        text: b.pieces == 0
                            ? l10n.anNoOutput
                            : _pieces
                            ? l10n.piecesCount(b.pieces.round())
                            // Work without a price yet.
                            : b.amount == 0
                            ? l10n.ratePending
                            : formatPeso(b.amount),
                        empty: b.pieces == 0,
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// Predictive: the average of the last 4 full weeks (Ken's choice).
class _NextWeek extends StatelessWidget {
  const _NextWeek({required this.f});
  final Forecast f;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!f.enough) return InfoNote(l10n.anNotEnough(f.weeks));
    final t = Theme.of(context).textTheme;
    final small = t.bodySmall?.copyWith(color: Brand.muted);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: whiteBox,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(formatWeek(context, f.from), style: small),
          Text(
            l10n.anAbout(formatPeso(f.amount)),
            style: t.titleLarge?.copyWith(
              color: Brand.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(l10n.anAboutPieces(wholeText(f.pieces))),
          const SizedBox(height: 4),
          Text(l10n.anForecastHow(f.weeks), style: small),
        ],
      ),
    );
  }
}

/// Prescriptive: what to do next, the most urgent first.
class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.items, required this.onOpenRequests});
  final List<Map<String, dynamic>> items;
  final VoidCallback onOpenRequests;

  static String? _text(AppLocalizations l, Map<String, dynamic> x) {
    String v(String k) => '${x[k] ?? ''}';
    return switch (x['code']) {
      'price_missing' => l.anDoPriceMissing(
        v('style'),
        v('operation'),
        v('count'),
      ),
      'request_waiting' => l.anDoRequestWaiting(v('name'), v('days')),
      'low_output' when ((x['zero_days'] as num?) ?? 0) > 0 =>
        l.anDoLowOutputZero(v('name'), v('percent'), v('zero_days')),
      'low_output' => l.anDoLowOutput(v('name'), v('percent')),
      'operation_behind' => l.anDoOperationBehind(
        v('style'),
        v('operation'),
        v('pieces'),
        v('middle'),
      ),
      'forgot_time_out' => l.anDoForgotTimeOut(v('name'), v('count')),
      // A newer server rule this app version does not know yet.
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = [
      for (final x in items)
        if (_text(l10n, x) case final text?)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 10,
                backgroundColor: Color(0xFFFFF1DF),
                child: Icon(
                  Icons.priority_high,
                  size: 13,
                  color: Color(0xFF874400),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(text),
                    if (x['code'] == 'request_waiting')
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: onOpenRequests,
                        child: Text(l10n.anOpenRequests),
                      ),
                  ],
                ),
              ),
            ],
          ),
    ];
    return rows.isEmpty
        ? NoticeBox(l10n.anNothingToDo, kind: BadgeKind.ok)
        : LineList(children: rows);
  }
}

/// Diagnostic: the change split into work days and work per day.
class _Why extends StatelessWidget {
  const _Why({required this.a});
  final Analytics a;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final d = a.drivers;
    if (d == null) return InfoNote(l10n.anNoCompare);
    final t = Theme.of(context).textTheme;
    Widget line(String label, double v, [String? note]) => Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label),
              if (note != null)
                Text(note, style: t.bodySmall?.copyWith(color: Brand.muted)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '${v < 0 ? '−' : '+'}${formatPeso(v.abs())}',
          style: t.bodyLarge?.copyWith(
            color: Brand.navy,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
    final now = a.now, before = a.previous;
    return LineList(
      children: [
        line(l10n.anChangeTotal, d.total),
        line(
          l10n.anFromDays,
          d.days,
          l10n.anBeforeNow(before.workerDays, now.workerDays),
        ),
        line(
          l10n.anFromPerDay,
          d.perDay,
          l10n.anBeforeNow(
            formatPeso(before.amount / before.workerDays),
            formatPeso(now.workerDays == 0 ? 0 : now.amount / now.workerDays),
          ),
        ),
      ],
    );
  }
}

class _EmployeeLine extends StatelessWidget {
  const _EmployeeLine(this.e);
  final EmployeeInsight e;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final small = t.bodySmall?.copyWith(color: Brand.muted);
    final p = e.changePct;
    String money(double? v) => v == null ? '—' : formatPeso(v);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                e.name,
                style: t.titleSmall?.copyWith(
                  color: Brand.navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (p == null)
              Text(
                e.unpriced > 0 ? l10n.ratePending : l10n.anNoUsual,
                style: small,
              )
            else
              Text(p < 0 ? '−${-p}%' : '+$p%'),
            if (e.low) ...[
              const SizedBox(width: 8),
              StatusBadge(l10n.anLow, kind: BadgeKind.pending),
            ],
          ],
        ),
        const SizedBox(height: 2),
        Text(
          '${l10n.dayCount(e.days)} · ${l10n.piecesCount(e.pieces)} · '
          '${e.unpriced > 0 && e.amount == 0 ? l10n.ratePending : formatPeso(e.amount)}',
          style: small,
        ),
        Text(
          '${l10n.anPerDayShort}: ${money(e.perDay)} · '
          '${l10n.anUsual}: ${money(e.usual)}',
          style: small,
        ),
      ],
    );
  }
}
