import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/output_models.dart';
import 'output_widgets.dart';
import '../../../core/widgets/popups.dart';

/// One day in a list (Your Output, Dina's Employee page): date, status,
/// pieces and amount. Tapping it opens [showDayDetails] (Ken: a pop-up, not
/// a list that opens up and down).
class DayCard extends StatelessWidget {
  const DayCard({
    super.key,
    required this.day,
    required this.catalog,
    this.forAdmin = false,
  });
  final WorkDay day;
  final OutputCatalog catalog;

  /// Dina's pop-up starts with the estimated amount.
  final bool forAdmin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final earnings = Earnings.of(day.entries, catalog);
    final paid = day.status == DayStatus.paid;
    final onlyPending = earnings.hasPending && earnings.total == 0;
    final date = formatDay(context, day.date);
    final strong = t.titleSmall?.copyWith(
      color: Brand.navy,
      fontSize: 16,
      fontWeight: FontWeight.w800,
    );
    final muted = t.bodySmall?.copyWith(color: Brand.muted);

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Brand.line),
      ),
      child: Semantics(
        button: true,
        label: l10n.openDayDetails(date),
        child: InkWell(
          onTap: () => showDayDetails(
            context,
            day: day,
            catalog: catalog,
            forAdmin: forAdmin,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(date, style: strong),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          DayStatusBadge(day.status, short: true),
                          if (day.autoTimedOut) const AutoTimeOutBadge(),
                          Text(l10n.piecesCount(earnings.pieces), style: muted),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      onlyPending
                          ? l10n.ratePending
                          : formatPeso(earnings.total),
                      style: paid
                          ? strong?.copyWith(color: context.statusColors.okFg)
                          : strong,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      paid ? l10n.paidLabel : l10n.estimatedLabel,
                      style: muted,
                    ),
                  ],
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

/// The full details of one day in a pop-up: status, times, the table of
/// every output, and the notes that apply. It closes with the X, Back or a
/// tap outside.
Future<void> showDayDetails(
  BuildContext context, {
  required WorkDay day,
  required OutputCatalog catalog,
  bool forAdmin = false,
}) => showRedesignPopup<void>(
  context,
  dismissible: true,
  fadeOnly: forAdmin,
  list: true,
  child: _DayDetails(day: day, catalog: catalog, forAdmin: forAdmin),
);

class _DayDetails extends StatefulWidget {
  const _DayDetails({
    required this.day,
    required this.catalog,
    this.onBack,
    this.forAdmin = false,
  });
  final bool forAdmin;
  final WorkDay day;
  final OutputCatalog catalog;

  /// Opened inside another pop-up: "Go back" returns to it. Its scroll bar
  /// is hidden there (the History draft).
  final VoidCallback? onBack;

  @override
  State<_DayDetails> createState() => _DayDetailsState();
}

class _DayDetailsState extends State<_DayDetails> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final day = widget.day;
    final earnings = Earnings.of(day.entries, widget.catalog);
    final muted = t.bodyMedium?.copyWith(color: Brand.muted);
    final note = t.bodySmall?.copyWith(
      color: context.statusColors.pendingFg,
      fontWeight: FontWeight.w700,
    );
    TextSpan bold(String text) => TextSpan(
      text: text,
      style: const TextStyle(fontWeight: FontWeight.w800),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 6, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: PopupHeader(formatDay(context, day.date)),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              DayStatusBadge(day.status, short: true),
              if (day.autoTimedOut) const AutoTimeOutBadge(),
            ],
          ),
          if (day.timeIn != null) ...[
            const SizedBox(height: 7),
            Text.rich(
              TextSpan(
                children: [
                  bold(l10n.repTimeIn),
                  TextSpan(text: ' ${formatTime(context, day.timeIn!)}'),
                  if (day.timeOut != null) ...[
                    const TextSpan(text: ' · '),
                    bold(l10n.repTimeOut),
                    TextSpan(text: ' ${formatTime(context, day.timeOut!)}'),
                  ],
                ],
              ),
              style: muted,
            ),
          ],
          const SizedBox(height: 8),
          Flexible(
            child: Scrollbar(
              controller: _scroll,
              thumbVisibility: widget.onBack == null,
              child: SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.forAdmin) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Brand.softBlue,
                          border: Border.all(color: Brand.softBlueLine),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.estimatedOutput, style: muted),
                            Text(
                              formatPeso(earnings.total),
                              style: t.headlineSmall?.copyWith(
                                color: Brand.navy,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              l10n.piecesCount(earnings.pieces),
                              style: muted,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (day.entries.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          day.zeroReason == null
                              ? (widget.forAdmin
                                    ? l10n.noOperations
                                    : l10n.noOutputYet)
                              : l10n.zeroDayNote(
                                  zeroReasonText(l10n, day.zeroReason!),
                                ),
                          style: t.bodyMedium,
                        ),
                      )
                    else
                      EarningsTable(
                        entries: day.entries,
                        catalog: widget.catalog,
                      ),
                    for (final r in day.removed)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          l10n.removedLine(
                            '${r.operation} · ${l10n.piecesCount(r.pieces)}',
                          ),
                          style: note,
                        ),
                      ),
                    if (earnings.hasPending)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          l10n.ratePendingNote,
                          style: note?.copyWith(fontWeight: FontWeight.w400),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (widget.onBack != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: TextButton.icon(
                  onPressed: widget.onBack,
                  icon: const Icon(Icons.chevron_left, size: 20),
                  label: Text(l10n.goBack),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A pop-up with a [summary] whose days open inside the same pop-up: the
/// day slides in from the right, "Go back" (or the phone's Back) slides the
/// summary back in. The X closes everything.
class DayDrillPopup extends StatefulWidget {
  const DayDrillPopup({
    super.key,
    required this.title,
    required this.catalog,
    required this.summary,
  });
  final String title;
  final OutputCatalog catalog;

  /// Builds the scrolling summary. `openDay` shows a day; `last` is the day
  /// the person just came back from (it gets the focus).
  final Widget Function(
    BuildContext context,
    ValueChanged<WorkDay> openDay,
    WorkDay? last,
  )
  summary;

  @override
  State<DayDrillPopup> createState() => _DayDrillPopupState();
}

class _DayDrillPopupState extends State<DayDrillPopup> {
  WorkDay? _day;
  WorkDay? _last;

  void _back() => setState(() {
    _last = _day;
    _day = null;
  });

  @override
  Widget build(BuildContext context) {
    final day = _day;
    return PopScope(
      canPop: day == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: RiseIn(
        key: ValueKey(day != null),
        play: day != null || _last != null,
        distance: 0,
        slide: day != null ? 24 : -24,
        from: .35,
        duration: const Duration(milliseconds: 185),
        child: day != null
            ? _DayDetails(day: day, catalog: widget.catalog, onBack: _back)
            : Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PopupHeader(widget.title),
                    const SizedBox(height: 6),
                    Flexible(
                      child: widget.summary(
                        context,
                        (d) => setState(() => _day = d),
                        _last,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Scrolls [child], starting at [initial] and reporting where it is, so the
/// place is the same after coming back. No scroll bar.
class KeepOffset extends StatefulWidget {
  const KeepOffset({
    super.key,
    required this.initial,
    required this.onChanged,
    required this.child,
  });
  final double initial;
  final ValueChanged<double> onChanged;
  final Widget child;

  @override
  State<KeepOffset> createState() => _KeepOffsetState();
}

class _KeepOffsetState extends State<KeepOffset> {
  late final ScrollController _scroll = ScrollController(
    initialScrollOffset: widget.initial,
  )..addListener(() => widget.onChanged(_scroll.offset));

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SingleChildScrollView(controller: _scroll, child: widget.child);
}

/// The list of days, or a message when there are none.
class DayList extends StatelessWidget {
  const DayList({
    super.key,
    required this.days,
    required this.catalog,
    required this.emptyText,
    this.changed = const {},
    this.forAdmin = false,
  });
  final bool forAdmin;
  final List<WorkDay> days;
  final OutputCatalog catalog;
  final String emptyText;

  /// Ids of the days that just changed: they fade in while they rise.
  final Set<String> changed;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) {
      return EmptyCard(emptyText);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, d) in days.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          RiseIn(
            key: ValueKey((d.id ?? d.date, changed.contains(d.id))),
            play: changed.contains(d.id),
            distance: 8,
            from: 0,
            duration: const Duration(milliseconds: 260),
            child: DayCard(day: d, catalog: catalog, forAdmin: forAdmin),
          ),
        ],
      ],
    );
  }
}

/// White card with one line, for a list without anything in it.
class EmptyCard extends StatelessWidget {
  const EmptyCard(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 24),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: Brand.line),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: Brand.navy, fontWeight: FontWeight.w700),
    ),
  );
}
