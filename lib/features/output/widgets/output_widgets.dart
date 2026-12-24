import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/output_models.dart';
import '../screens/notices_page.dart';
import '../../../core/widgets/popups.dart';

// ------------------------------------------------------------- formatting

String _tag(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

/// "Thu, Dec 19" (or the Filipino form).
String formatDay(BuildContext context, DateTime d) =>
    DateFormat.MMMEd(_tag(context)).format(d);

/// "8:05 AM".
String formatTime(BuildContext context, DateTime d) =>
    DateFormat.jm(_tag(context)).format(d);

/// "₱1,234.50".
String formatPeso(double v) => NumberFormat.currency(
  locale: 'en_PH',
  symbol: '₱',
  decimalDigits: 2,
).format(v);

String formatRate(double v) => formatPeso(v);

/// "Dec 14–20" (or "Dec 28 – Jan 3") for the Monday–Sunday payroll week.
String formatWeek(BuildContext context, DateTime monday) {
  final sunday = monday.add(const Duration(days: 6));
  final f = DateFormat.MMMd(_tag(context));
  return monday.month == sunday.month
      ? '${f.format(monday)}–${sunday.day}'
      : '${f.format(monday)} – ${f.format(sunday)}';
}

/// What [days] are worth together (lines without a price count as 0).
double totalOfDays(Iterable<WorkDay> days, OutputCatalog catalog) =>
    days.fold(0, (sum, d) => sum + Earnings.of(d.entries, catalog).total);

/// Monday of the payroll week that holds [d] (week = Monday–Sunday).
DateTime mondayOf(DateTime d) =>
    DateTime(d.year, d.month, d.day).subtract(Duration(days: d.weekday - 1));

// ---------------------------------------------------------------- status

/// [short] = "Awaiting" instead of "Awaiting Dina" (Your Output).
String dayStatusText(
  AppLocalizations l10n,
  DayStatus s, {
  bool short = false,
}) => switch (s) {
  DayStatus.notStarted => l10n.statusNotStarted,
  DayStatus.recording => l10n.statusRecording,
  DayStatus.recorded => l10n.statusRecorded,
  DayStatus.awaiting => short ? l10n.statusAwaiting : l10n.statusAwaitingDina,
  DayStatus.paid => l10n.statusPaid,
};

class DayStatusBadge extends StatelessWidget {
  const DayStatusBadge(this.status, {super.key, this.short = false});
  final DayStatus status;
  final bool short;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StatusBadge(
      dayStatusText(l10n, status, short: short),
      kind: switch (status) {
        DayStatus.notStarted => BadgeKind.info,
        DayStatus.recording => BadgeKind.error, // red = recording now
        DayStatus.recorded => BadgeKind.done,
        DayStatus.awaiting => BadgeKind.pending,
        DayStatus.paid => BadgeKind.ok,
      },
    );
  }
}

/// A small heading inside the page body.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key, this.trailing});
  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              text,
              style: t.titleMedium?.copyWith(
                color: Brand.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        if (trailing != null)
          Text(trailing!, style: t.bodySmall?.copyWith(color: Brand.muted)),
      ],
    );
  }
}

// ----------------------------------------------------------- entry tile

/// One recorded entry: operation, style, pieces; Edit while open.
class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry, this.onEdit});
  final OutputEntry entry;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.operation,
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  entry.style,
                  style: t.bodySmall?.copyWith(color: Brand.muted),
                ),
              ],
            ),
          ),
          Text(
            l10n.piecesCount(entry.pieces),
            style: t.titleSmall?.copyWith(
              color: Brand.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (onEdit != null)
            TextButton(
              onPressed: onEdit,
              style: TextButton.styleFrom(
                minimumSize: const Size(56, 48),
                foregroundColor: Brand.tealInk,
              ),
              child: Text(
                l10n.editEntry,
                semanticsLabel: '${l10n.editEntry} ${entry.operation}',
              ),
            ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------- earnings table

/// What Dina changed on a line in her review, as short notes:
/// "Changed from Polo Straight · Hemming", "Changed 30 to 28",
/// "Added in review". Empty when the line is as the employee entered it.
List<String> reviewNotes(AppLocalizations l10n, OutputEntry e) => [
  if (e.addedInReview) l10n.addedInReview,
  if (e.wasRelabelled) l10n.changedFromLine(e.originalLabel!),
  if (e.wasCorrected) l10n.correctedFrom('${e.originalPieces}', '${e.pieces}'),
];

/// Operation | Pieces | Rate | Amount, with a Total row. A missing rate
/// shows "Pending" – never a made-up amount.
class EarningsTable extends StatelessWidget {
  const EarningsTable({
    super.key,
    required this.entries,
    required this.catalog,
  });
  final List<OutputEntry> entries;
  final OutputCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final small = t.bodySmall?.copyWith(color: Brand.muted);
    final head = small?.copyWith(fontWeight: FontWeight.w700);
    final cell = t.bodyMedium;
    final bold = t.bodyMedium?.copyWith(
      fontWeight: FontWeight.w800,
      color: Brand.navy,
    );
    final earnings = Earnings.of(entries, catalog);
    const line = BorderSide(color: Brand.line);

    Widget pad(Widget w, {bool right = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 3),
      child: Align(
        alignment: right ? Alignment.centerRight : Alignment.centerLeft,
        child: w,
      ),
    );

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(3.2),
        1: FlexColumnWidth(1.3),
        2: FlexColumnWidth(1.5),
        3: FlexColumnWidth(1.9),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: const TableBorder(horizontalInside: line),
      children: [
        TableRow(
          children: [
            pad(Text(l10n.operationLabel, style: head)),
            pad(Text(l10n.colPieces, style: head), right: true),
            pad(Text(l10n.colRate, style: head), right: true),
            pad(Text(l10n.colAmount, style: head), right: true),
          ],
        ),
        for (final e in entries)
          () {
            final rate = catalog.rateOf(e);
            return TableRow(
              children: [
                pad(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.operation, style: cell),
                      Text(e.style, style: small),
                      for (final n in reviewNotes(l10n, e))
                        Text(
                          n,
                          style: small?.copyWith(
                            color: context.statusColors.pendingFg,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
                pad(Text('${e.pieces}', style: cell), right: true),
                pad(
                  Text(rate == null ? '—' : formatRate(rate), style: cell),
                  right: true,
                ),
                pad(
                  rate == null
                      ? Text(
                          l10n.ratePending,
                          textAlign: TextAlign.right,
                          style: small?.copyWith(
                            color: context.statusColors.pendingFg,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : Text(formatPeso(rate * e.pieces), style: cell),
                  right: true,
                ),
              ],
            );
          }(),
        TableRow(
          children: [
            pad(Text(l10n.totalLabel, style: bold)),
            pad(Text('${earnings.pieces}', style: bold), right: true),
            pad(const SizedBox.shrink()),
            pad(Text(formatPeso(earnings.total), style: bold), right: true),
          ],
        ),
      ],
    );
  }
}

/// Shown at the top of a screen when the last read from the server failed,
/// with Try again. Nothing is shown otherwise.
class LoadProblem extends StatelessWidget {
  const LoadProblem({super.key, required this.show, required this.onRetry});
  final bool show;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (!show) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NoticeBox(l10n.loadFailed, kind: BadgeKind.error),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.refresh),
              label: Text(l10n.tryAgain),
              onPressed: onRetry,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bell in the app bar: Dina's changes to this employee's output (Ken:
/// notified inside the app). A red count shows the new ones; opening the
/// list marks them read.
class NoticesButton extends ConsumerWidget {
  const NoticesButton({super.key, required this.count, this.round = false});
  final int count;

  /// The redesign's white circle (Record Input).
  final bool round;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: count > 0 ? l10n.noticesButton(count) : l10n.noticesTitle,
      style: round ? roundIconStyle : null,
      onPressed: () => showNotices(context),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: Icon(
          count > 0 ? Icons.notifications_active : Icons.notifications_none,
        ),
      ),
    );
  }
}

/// The zero-output reason in the app language: the server's automatic
/// "Forgot to time out" reason is shown translated (Ken, 2026-12-21).
String zeroReasonText(AppLocalizations l10n, String reason) =>
    reason == autoTimeOutReason ? l10n.autoTimeOutReasonText : reason;

/// Marks a day closed automatically at 12:00 AM (Ken, 2026-12-21).
class AutoTimeOutBadge extends StatelessWidget {
  const AutoTimeOutBadge({super.key});

  @override
  Widget build(BuildContext context) => StatusBadge(
    AppLocalizations.of(context).autoTimeOutBadge,
    kind: BadgeKind.pending,
  );
}
