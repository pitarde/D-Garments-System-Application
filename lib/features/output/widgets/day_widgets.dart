import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/output_models.dart';
import 'output_widgets.dart';

/// One day in a list (Your Output, History): date, amount, status and
/// pieces. Tapping it opens [showDayDetails] (Ken: a pop-up, not a list that
/// opens up and down).
class DayCard extends StatelessWidget {
  const DayCard({super.key, required this.day, required this.catalog});
  final WorkDay day;
  final OutputCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final earnings = Earnings.of(day.entries, catalog);
    final paid = day.status == DayStatus.paid;
    final onlyPending = earnings.hasPending && earnings.total == 0;
    final date = formatDay(context, day.date);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        label: l10n.openDayDetails(date),
        child: InkWell(
          onTap: () => showDayDetails(context, day: day, catalog: catalog),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              date,
                              style: t.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                onlyPending
                                    ? l10n.ratePending
                                    : formatPeso(earnings.total),
                                style: t.titleSmall?.copyWith(
                                  color: paid
                                      ? context.statusColors.okFg
                                      : Brand.navy,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                paid ? l10n.paidLabel : l10n.estimatedLabel,
                                style: t.labelSmall?.copyWith(
                                  color: Brand.muted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          DayStatusBadge(day.status),
                          if (day.autoTimedOut) const AutoTimeOutBadge(),
                          Text(
                            l10n.piecesCount(earnings.pieces),
                            style: t.bodySmall?.copyWith(color: Brand.muted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, color: Brand.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The full details of one day in a pop-up: times, the table of every
/// output, and the notes. The middle scrolls; Close stays at the bottom.
Future<void> showDayDetails(
  BuildContext context, {
  required WorkDay day,
  required OutputCatalog catalog,
}) => showDialog<void>(
  context: context,
  builder: (_) => _DayDetailsDialog(day: day, catalog: catalog),
);

class _DayDetailsDialog extends StatelessWidget {
  const _DayDetailsDialog({required this.day, required this.catalog});
  final WorkDay day;
  final OutputCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final earnings = Earnings.of(day.entries, catalog);
    final paid = day.status == DayStatus.paid;
    final muted = t.bodySmall?.copyWith(color: Brand.muted);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: kContentMaxWidth,
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        formatDay(context, day.date),
                        style: t.titleLarge?.copyWith(
                          color: Brand.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  DayStatusBadge(day.status),
                ],
              ),
              if (day.autoTimedOut) ...[
                const SizedBox(height: 6),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AutoTimeOutBadge(),
                ),
              ],
              const SizedBox(height: 4),
              Text(
                [
                  if (day.timeIn != null)
                    day.timeOut == null
                        ? l10n.timedInAt(formatTime(context, day.timeIn!))
                        : l10n.timeInOut(
                            formatTime(context, day.timeIn!),
                            formatTime(context, day.timeOut!),
                          ),
                  l10n.piecesCount(earnings.pieces),
                ].join(' · '),
                style: muted,
              ),
              const SizedBox(height: 10),
              Flexible(
                child: Scrollbar(
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(right: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (day.entries.isEmpty)
                          Text(
                            day.zeroReason == null
                                ? l10n.noOutputYet
                                : l10n.zeroDayNote(
                                    zeroReasonText(l10n, day.zeroReason!),
                                  ),
                            style: t.bodyMedium,
                          )
                        else
                          EarningsTable(entries: day.entries, catalog: catalog),
                        for (final r in day.removed)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              l10n.removedLine(
                                '${r.operation} · ${l10n.piecesCount(r.pieces)}',
                              ),
                              style: t.bodySmall?.copyWith(
                                color: context.statusColors.pendingFg,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        if (earnings.hasPending) ...[
                          const SizedBox(height: 8),
                          Text(
                            l10n.ratePendingNote,
                            style: t.bodySmall?.copyWith(
                              color: context.statusColors.pendingFg,
                            ),
                          ),
                        ],
                        if (day.status == DayStatus.recording) ...[
                          const SizedBox(height: 8),
                          Text(l10n.stillRecording, style: muted),
                        ] else if (!paid && day.entries.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(l10n.estimatedNote, style: muted),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                autofocus: true,
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.closeLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The list of days, or a message when there are none.
class DayList extends StatelessWidget {
  const DayList({
    super.key,
    required this.days,
    required this.catalog,
    required this.emptyText,
  });
  final List<WorkDay> days;
  final OutputCatalog catalog;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            emptyText,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: Brand.muted),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, d) in days.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          DayCard(day: d, catalog: catalog),
        ],
      ],
    );
  }
}
