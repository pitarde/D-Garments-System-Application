import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/data/models.dart';
import '../data/output_models.dart';
import '../output_controller.dart';
import '../widgets/day_widgets.dart';
import '../widgets/output_widgets.dart';
import '../widgets/request_payment.dart';

/// Your Output (Module 2): this week's not-yet-paid amount first, then the
/// unpaid days, newest first, with status chips (Ken: All by default, then
/// Recording, Recorded and Awaiting Dina). Paid days are not here; they are
/// in Payment → Paid history. Tapping a day opens its details in a pop-up
/// (Dina's changes show only there). Amounts are "Estimated" until Dina
/// pays; a missing rate shows "Rate pending".
class YourOutputScreen extends ConsumerStatefulWidget {
  const YourOutputScreen({
    super.key,
    required this.profile,
    required this.navigationBar,
  });
  final Profile profile;
  final Widget navigationBar;

  @override
  ConsumerState<YourOutputScreen> createState() => _YourOutputScreenState();
}

/// The filter choices, in Ken's order. null = All. Paid days are not on
/// this screen (they are in Payment → Paid history – Ken, 2026-12-19).
const _filters = <DayStatus?>[
  null,
  DayStatus.recording,
  DayStatus.recorded,
  DayStatus.awaiting,
];

class _YourOutputScreenState extends ConsumerState<YourOutputScreen> {
  /// Opening the screen always starts on All.
  DayStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(outputControllerProvider);
    final catalog = ref.watch(outputCatalogProvider);
    final days = s.allDays.where((d) => d.status != DayStatus.paid).toList();
    final shown = _filter == null
        ? days
        : days.where((d) => d.status == _filter).toList();

    return ScreenFrame(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        leading: const Padding(
          padding: EdgeInsets.all(8),
          child: AppLogo(height: 32),
        ),
        actions: [NoticesButton(count: s.unreadNotices)],
      ),
      bottomNavigationBar: widget.navigationBar,
      // Request payment: a round icon button (Ken, 2026-12-19). The icon
      // is cash notes; the tooltip names it for long press and screen
      // readers.
      floatingActionButton: RoundActionButton(
        icon: Icons.payments_outlined,
        tooltip: l10n.requestPayment,
        busy: s.requesting,
        onPressed: () => askForPayment(context, ref),
      ),
      title: l10n.navYourOutput,
      subtitle: l10n.outputSubtitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoadProblem(
            show: s.loadError,
            onRetry: ref.read(outputControllerProvider.notifier).refresh,
          ),
          _WeekCard(today: s.today.date, days: days, catalog: catalog),
          const SizedBox(height: 16),
          // Status filter chips with counts; All when the screen opens.
          Semantics(
            label: l10n.filterLabel,
            container: true,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final f in _filters) ...[
                    ChoiceChip(
                      label: Text(
                        '${f == null ? l10n.filterAll : dayStatusText(l10n, f)}'
                        ' (${f == null ? days.length : days.where((d) => d.status == f).length})',
                      ),
                      selected: _filter == f,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          DayList(
            days: shown,
            catalog: catalog,
            emptyText: days.isEmpty ? l10n.noDaysYet : l10n.noDaysForFilter,
          ),
          if (s.isSample) ...[
            const SizedBox(height: 16),
            NoticeBox(l10n.sampleDataNote, icon: Icons.science_outlined),
          ],
        ],
      ),
    );
  }
}

/// This Monday–Sunday week: what is not paid yet, and pieces (paid days
/// are in Payment).
class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.today,
    required this.days,
    required this.catalog,
  });
  final DateTime today;
  final List<WorkDay> days;
  final OutputCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final monday = mondayOf(today);
    final week = days.where(
      (d) => !d.date.isBefore(monday) && d.date.difference(monday).inDays < 7,
    );
    var unpaid = 0.0, pieces = 0;
    for (final d in week) {
      final e = Earnings.of(d.entries, catalog);
      pieces += e.pieces;
      unpaid += e.total;
    }

    Widget figure(String label, double value, Color color) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.bodySmall?.copyWith(color: Brand.muted)),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatPeso(value),
              style: t.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.thisWeek(formatWeek(context, monday)),
                    style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  l10n.piecesCount(pieces),
                  style: t.bodySmall?.copyWith(color: Brand.muted),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(children: [figure(l10n.unpaidLabel, unpaid, Brand.navy)]),
            const SizedBox(height: 8),
            Text(
              l10n.askPaymentNote,
              style: t.bodySmall?.copyWith(color: Brand.muted),
            ),
          ],
        ),
      ),
    );
  }
}
