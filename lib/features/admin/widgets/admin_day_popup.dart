import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/connection/connection.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/popups.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../output/data/output_models.dart';
import '../../output/widgets/entry_form.dart';
import '../../output/widgets/output_widgets.dart';
import '../admin_controller.dart';
import 'admin_widgets.dart';

/// One day of a request for Dina (GPT's Admin Requests draft, 2026-12-23):
/// the day total, then one card per line. The ⋯ menu of a line has Edit,
/// Delete and Add missing; the form and the delete question pop up in
/// its place. Read-only when another admin is reviewing.
Future<void> showAdminDay(
  BuildContext context, {
  required String requestId,
  required int dayIndex,
  required String me,
}) => showRedesignPopup<void>(
  context,
  fadeOnly: true,
  list: true,
  child: _AdminDay(requestId: requestId, dayIndex: dayIndex, me: me),
);

enum _View { day, edit, delete }

class _AdminDay extends ConsumerStatefulWidget {
  const _AdminDay({
    required this.requestId,
    required this.dayIndex,
    required this.me,
  });
  final String requestId;
  final int dayIndex;
  final String me;

  @override
  ConsumerState<_AdminDay> createState() => _AdminDayState();
}

class _AdminDayState extends ConsumerState<_AdminDay> {
  var _view = _View.day;

  /// The line being edited or deleted; null while adding one.
  OutputEntry? _entry;
  bool _busy = false;

  AdminController get _c => ref.read(adminControllerProvider.notifier);

  void _show(_View view, [OutputEntry? entry]) {
    setState(() {
      _view = view;
      _entry = entry;
    });
    popInAgain(context);
  }

  /// Runs a change; back to the day when it was saved. A problem shows as a
  /// toast (Ken, 2026-12-20) and the form stays as it was.
  Future<bool> _run(Future<AdminChange> Function() change) async {
    if (_busy) return false;
    setState(() => _busy = true);
    final result = await change();
    if (!mounted) return false;
    setState(() => _busy = false);
    if (result == AdminChange.ok) {
      _show(_View.day);
      return true;
    }
    ref
        .read(toastProvider.notifier)
        .show(
          (l10n) => switch (result) {
            AdminChange.ok => '',
            AdminChange.notYours => l10n.notYourRequest,
            AdminChange.noRateForPaid => l10n.noRateForPaid,
            AdminChange.failed => l10n.notSavedTryAgain,
          },
        );
    return false;
  }

  Future<bool> _save(EntrySaved v) => _run(
    () => _c.saveLine(
      requestId: widget.requestId,
      dayIndex: widget.dayIndex,
      entryId: _entry?.id,
      style: v.style,
      operation: v.operation,
      pieces: v.pieces,
      me: widget.me,
    ),
  );

  Future<bool> _delete() => _run(
    () => _c.deleteLine(
      requestId: widget.requestId,
      dayIndex: widget.dayIndex,
      entryId: _entry!.id,
      me: widget.me,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(adminControllerProvider);
    final r = s.request(widget.requestId);
    return PopScope(
      // The form handles Back itself (it has its own lists).
      canPop: _view != _View.delete && !_busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy && _view == _View.delete) _show(_View.day);
      },
      child: switch (_view) {
        _View.day => _DayView(
          requestId: widget.requestId,
          dayIndex: widget.dayIndex,
          me: widget.me,
          onEdit: (e) => _show(_View.edit, e),
          onDelete: (e) => _show(_View.delete, e),
          onAdd: () => _show(_View.edit),
        ),
        _View.edit => EntryForm(
          catalog: catalogFor(ref, s.employee(r.employeeId)),
          entry: _entry,
          title: _entry == null ? l10n.addMissingTitle : l10n.editOutput,
          note: l10n.lineFormNote,
          allowDelete: false,
          onSave: _save,
          onCancel: () => _show(_View.day),
        ),
        _View.delete => _deleteView(l10n),
      },
    );
  }

  Widget _deleteView(AppLocalizations l10n) => SingleChildScrollView(
    padding: const EdgeInsets.all(18),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PopupHeader(l10n.deleteLineTitle, locked: _busy),
        const SizedBox(height: 6),
        Text(
          l10n.deleteLineBody(
            '${_entry!.operation} · ${l10n.piecesCount(_entry!.pieces)}',
          ),
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Brand.muted),
        ),
        const SizedBox(height: 16),
        PopupActions(
          danger: true,
          busy: _busy,
          cancelLabel: l10n.cancel,
          onCancel: () => _show(_View.day),
          label: l10n.deleteLine,
          onPressed: _delete,
        ),
      ],
    ),
  );
}

class _DayView extends ConsumerStatefulWidget {
  const _DayView({
    required this.requestId,
    required this.dayIndex,
    required this.me,
    required this.onEdit,
    required this.onDelete,
    required this.onAdd,
  });
  final String requestId;
  final int dayIndex;
  final String me;
  final ValueChanged<OutputEntry> onEdit, onDelete;
  final VoidCallback onAdd;

  @override
  ConsumerState<_DayView> createState() => _DayViewState();
}

class _DayViewState extends ConsumerState<_DayView> {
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
    final s = ref.watch(adminControllerProvider);
    final catalog = ref.watch(adminCatalogProvider);
    final r = s.request(widget.requestId);
    final day = r.days[widget.dayIndex];
    final earnings = Earnings.of(day.entries, catalog);
    final pending = day.entries.where((e) => catalog.rateOf(e) == null).length;
    final editable = ref
        .read(adminControllerProvider.notifier)
        .canEdit(r, widget.me);
    final muted = t.bodyMedium?.copyWith(color: Brand.muted);
    final warn = t.bodySmall?.copyWith(
      color: context.statusColors.pendingFg,
      fontWeight: FontWeight.w700,
    );

    // Held sideways there is no room to keep the total in place.
    final short = MediaQuery.sizeOf(context).height < 500;
    final total = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Brand.softTeal,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(r.isPaid ? l10n.paidForDay : l10n.pricedForDay, style: muted),
          Text(
            formatPeso(earnings.total),
            style: t.headlineSmall?.copyWith(
              color: Brand.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            [
              l10n.piecesCount(earnings.pieces),
              if (pending > 0) l10n.ratePendingCount(pending),
            ].join(' · '),
            style: muted,
          ),
        ],
      ),
    );

    // The date, times and total stay; only the lines scroll.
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
          const SizedBox(height: 2),
          Text(dayTimes(context, l10n, day), style: muted),
          // Recorded without internet: the times are the phone's.
          // Auto time out: the day was closed at 12:00 AM (Ken).
          if (day.savedOffline || day.autoTimedOut)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (day.savedOffline)
                    StatusBadge(l10n.savedOffline, kind: BadgeKind.pending),
                  if (day.autoTimedOut) const AutoTimeOutBadge(),
                ],
              ),
            ),
          const SizedBox(height: 12),
          if (!short) ...[
            Padding(padding: const EdgeInsets.only(right: 12), child: total),
            const SizedBox(height: 14),
          ],
          Flexible(
            child: Scrollbar(
              controller: _scroll,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (short) ...[total, const SizedBox(height: 14)],
                    Row(
                      children: [
                        Expanded(
                          child: SectionHeading(
                            l10n.operationsRecorded,
                            trailing: l10n.lineCount(day.entries.length),
                          ),
                        ),
                        // No lines, so no line menu to add one from.
                        if (editable && day.entries.isEmpty)
                          _LineMenu(
                            tooltip: l10n.addMissingLine,
                            onAdd: widget.onAdd,
                          ),
                      ],
                    ),
                    if (day.entries.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          day.zeroReason == null
                              ? l10n.noOperations
                              : l10n.zeroDayNote(
                                  zeroReasonText(l10n, day.zeroReason!),
                                ),
                          style: t.bodyMedium,
                        ),
                      ),
                    for (final e in day.entries)
                      _LineCard(
                        entry: e,
                        rate: catalog.rateOf(e),
                        menu: editable
                            ? _LineMenu(
                                tooltip: l10n.lineActions(e.operation),
                                onEdit: () => widget.onEdit(e),
                                onDelete: () => widget.onDelete(e),
                                onAdd: widget.onAdd,
                              )
                            : null,
                      ),
                    for (final x in day.removed)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          l10n.removedLine(
                            '${x.operation} · ${l10n.piecesCount(x.pieces)}',
                          ),
                          style: warn,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ⋯ with Edit, Delete (red) and Add missing, in that order.
class _LineMenu extends StatelessWidget {
  const _LineMenu({
    required this.tooltip,
    required this.onAdd,
    this.onEdit,
    this.onDelete,
  });
  final String tooltip;
  final VoidCallback onAdd;
  final VoidCallback? onEdit, onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    PopupMenuItem<VoidCallback> item(
      String text,
      VoidCallback action, [
      Color color = Brand.navy,
    ]) => PopupMenuItem(
      value: action,
      child: Text(text, style: TextStyle(color: color)),
    );
    return PopupMenuButton<VoidCallback>(
      tooltip: tooltip,
      icon: const Icon(Icons.more_horiz, color: Brand.navy),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      position: PopupMenuPosition.under,
      popUpAnimationStyle: AnimationStyle.noAnimation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Brand.line),
      ),
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        if (onEdit != null) item(l10n.editEntry, onEdit!),
        if (onDelete != null) item(l10n.deleteLine, onDelete!, Brand.error),
        item(l10n.addMissingLine, onAdd),
      ],
    );
  }
}

/// One output line: operation, style, Pieces | Rate | Amount and the change
/// note.
class _LineCard extends StatelessWidget {
  const _LineCard({
    required this.entry,
    required this.rate,
    required this.menu,
  });
  final OutputEntry entry;
  final double? rate;
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final e = entry;
    final muted = t.bodySmall?.copyWith(color: Brand.muted);
    Widget measure(String label, String value, {bool end = false}) => Expanded(
      child: Column(
        crossAxisAlignment: end
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(label, style: muted),
          Text(
            value,
            style: t.bodyMedium?.copyWith(
              color: Brand.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: EdgeInsets.fromLTRB(13, menu == null ? 9 : 2, 4, 9),
      decoration: BoxDecoration(
        color: Brand.background,
        border: Border.all(color: Brand.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Name and style close together, beside the 48 dp menu.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.operation,
                      style: t.titleSmall?.copyWith(
                        color: Brand.navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(e.style, style: muted),
                  ],
                ),
              ),
              ?menu,
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 9),
            child: Column(
              children: [
                const Divider(height: 12, color: Brand.line),
                Row(
                  children: [
                    measure(l10n.colPieces, '${e.pieces}'),
                    measure(
                      l10n.ratePerPiece,
                      rate == null ? l10n.ratePending : formatRate(rate!),
                    ),
                    measure(
                      l10n.colAmount,
                      rate == null ? '—' : formatPeso(rate! * e.pieces),
                      end: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          for (final n in reviewNotes(l10n, e))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                n,
                style: t.bodySmall?.copyWith(
                  color: context.statusColors.pendingFg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
