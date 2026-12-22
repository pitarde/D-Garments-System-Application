import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/connection/connection.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../output/data/output_models.dart';
import '../../output/widgets/output_widgets.dart';
import '../admin_controller.dart';
import '../data/admin_models.dart';

String methodText(AppLocalizations l10n, PayMethod? m) =>
    m == PayMethod.gcash ? l10n.paymentGcash : l10n.paymentCash;

String kindText(AppLocalizations l10n, WorkerKind k) =>
    k == WorkerKind.inside ? l10n.workerInside : l10n.workerOutside;

/// Time in/out of a day (inside and outside workers alike).
String dayTimes(BuildContext context, AppLocalizations l10n, WorkDay d) =>
    d.timeIn == null
    ? l10n.notTimedIn
    : d.timeOut == null
    ? l10n.timedInAt(formatTime(context, d.timeIn!))
    : l10n.timeInOut(
        formatTime(context, d.timeIn!),
        formatTime(context, d.timeOut!),
      );

/// One payment request in a list (Requests, Employee detail).
class AdminRequestCard extends ConsumerWidget {
  const AdminRequestCard({
    super.key,
    required this.request,
    required this.onTap,
    this.showName = true,
  });
  final AdminRequest request;
  final VoidCallback onTap;
  final bool showName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(adminControllerProvider);
    final catalog = ref.watch(adminCatalogProvider);
    final r = request;
    final emp = s.employee(r.employeeId);
    final pending = r.pendingLines(catalog);
    final amount = r.isPaid ? (r.paidAmount ?? 0) : r.total(catalog);
    final when = r.isPaid
        ? l10n.paidOn(formatDay(context, r.paidAt!))
        : l10n.submittedOn(formatDay(context, r.requestedAt));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                            showName ? emp.name : when,
                            style: t.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        DayStatusBadge(
                          r.isPaid ? DayStatus.paid : DayStatus.awaiting,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      showName
                          ? '${kindText(l10n, emp.kind)} · ${emp.jobRole} · $when'
                          : '${l10n.dayCount(r.days.length)} · '
                                '${l10n.piecesCount(r.pieces)}',
                      style: t.bodySmall?.copyWith(color: Brand.muted),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (showName) ...[
                          StatusBadge(
                            l10n.dayCount(r.days.length),
                            kind: BadgeKind.info,
                          ),
                          StatusBadge(
                            l10n.piecesCount(r.pieces),
                            kind: BadgeKind.info,
                          ),
                        ],
                        if (pending > 0)
                          StatusBadge(
                            l10n.ratePendingCount(pending),
                            kind: BadgeKind.pending,
                          ),
                        if (r.adjustedBy != null)
                          StatusBadge(
                            l10n.adjustedBy(r.adjustedBy!),
                            kind: BadgeKind.info,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            formatPeso(amount),
                            style: t.titleMedium?.copyWith(
                              color: r.isPaid
                                  ? context.statusColors.okFg
                                  : Brand.navy,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          methodText(l10n, r.isPaid ? r.method : emp.method),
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
    );
  }
}

/// The catalog Dina picks from for [employee]: that job role's operations
/// only (same rule as the employee's own Add output; from the server).
OutputCatalog catalogFor(WidgetRef ref, AdminEmployee employee) =>
    employee.catalog;

/// Day details for Dina (GPT's redesign: information first). Date and day
/// total, then one card per line; Edit/Delete sit in a small menu on each
/// line, "Add missing line" is a quiet footer action. Read-only when
/// another admin is reviewing.
Future<void> showAdminDay(
  BuildContext context, {
  required String requestId,
  required int dayIndex,
  required String me,
}) => showDialog<void>(
  context: context,
  builder: (_) =>
      _AdminDayDialog(requestId: requestId, dayIndex: dayIndex, me: me),
);

class _AdminDayDialog extends ConsumerStatefulWidget {
  const _AdminDayDialog({
    required this.requestId,
    required this.dayIndex,
    required this.me,
  });
  final String requestId;
  final int dayIndex;
  final String me;

  @override
  ConsumerState<_AdminDayDialog> createState() => _AdminDayDialogState();
}

class _AdminDayDialogState extends ConsumerState<_AdminDayDialog> {
  AdminController get _c => ref.read(adminControllerProvider.notifier);

  /// Problems show as a toast (Ken, 2026-12-20), not as a box.
  void _show(AdminChange result) {
    if (result == AdminChange.ok) return;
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
  }

  Future<void> _editOrAdd(AdminEmployee emp, [OutputEntry? entry]) async {
    final l10n = AppLocalizations.of(context);
    final result = await showEntryForm(
      context,
      catalog: catalogFor(ref, emp),
      entry: entry,
      recentStyles: const [],
      recentOperations: const [],
      title: entry == null ? l10n.addMissingLine : l10n.editLineTitle,
      note: l10n.lineFormNote,
      allowDelete: false,
    );
    if (result is! EntrySaved || !mounted) return;
    _show(
      await _c.saveLine(
        requestId: widget.requestId,
        dayIndex: widget.dayIndex,
        entryId: entry?.id,
        style: result.style,
        operation: result.operation,
        pieces: result.pieces,
        me: widget.me,
      ),
    );
  }

  Future<void> _delete(OutputEntry e) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmSideBySide(
      context,
      title: l10n.deleteLineTitle,
      body: l10n.deleteLineBody(
        '${e.operation} · ${l10n.piecesCount(e.pieces)}',
      ),
      confirmLabel: l10n.deleteLine,
      destructive: true,
    );
    if (!ok || !mounted) return;
    _show(
      await _c.deleteLine(
        requestId: widget.requestId,
        dayIndex: widget.dayIndex,
        entryId: e.id,
        me: widget.me,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(adminControllerProvider);
    final catalog = ref.watch(adminCatalogProvider);
    final r = s.request(widget.requestId);
    final emp = s.employee(r.employeeId);
    final day = r.days[widget.dayIndex];
    final earnings = Earnings.of(day.entries, catalog);
    final pending = day.entries
        .where((e) => catalog.rateFor(e.style, e.operation) == null)
        .length;
    final editable = _c.canEdit(r, widget.me);
    final muted = t.bodySmall?.copyWith(color: Brand.muted);
    final warn = t.bodySmall?.copyWith(
      color: context.statusColors.pendingFg,
      fontWeight: FontWeight.w700,
    );

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: kContentMaxWidth,
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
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
                  IconButton(
                    tooltip: l10n.closeLabel,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  '${dayTimes(context, l10n, day)} · '
                  '${l10n.piecesCount(earnings.pieces)}',
                  style: muted,
                ),
              ),
              // Recorded without internet: the times are the phone's.
              // Auto time out: the day was closed at 12:00 AM (Ken).
              if (day.savedOffline || day.autoTimedOut)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (day.savedOffline)
                          StatusBadge(
                            l10n.savedOffline,
                            kind: BadgeKind.pending,
                          ),
                        if (day.autoTimedOut) const AutoTimeOutBadge(),
                      ],
                    ),
                  ),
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
                        // Day total first.
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF3F2),
                            border: Border.all(color: const Color(0xFFCDE3DF)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.pricedForDay, style: muted),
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
                                  l10n.lineCount(day.entries.length),
                                  if (pending > 0)
                                    l10n.ratePendingCount(pending),
                                ].join(' · '),
                                style: muted,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.operationsRecorded,
                                style: t.titleSmall?.copyWith(
                                  color: Brand.navy,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              l10n.lineCount(day.entries.length),
                              style: muted,
                            ),
                          ],
                        ),
                        if (day.entries.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              day.zeroReason == null
                                  ? l10n.noOutputYet
                                  : l10n.zeroDayNote(
                                      zeroReasonText(l10n, day.zeroReason!),
                                    ),
                              style: t.bodyMedium,
                            ),
                          ),
                        for (final e in day.entries)
                          _LineCard(
                            entry: e,
                            rate: catalog.rateFor(e.style, e.operation),
                            onEdit: editable ? () => _editOrAdd(emp, e) : null,
                            onDelete: editable ? () => _delete(e) : null,
                          ),
                        for (final x in day.removed)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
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
              const Divider(height: 20),
              Row(
                children: [
                  if (editable)
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          icon: const Icon(Icons.add),
                          label: Text(l10n.addMissingLine),
                          onPressed: () => _editOrAdd(emp),
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  OutlinedButton(
                    // The theme makes buttons full width; size it here.
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(96, 48),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.closeLabel),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One output line: operation, style, Pieces | Rate | Amount, the
/// change note, and a small labelled menu (Edit line / Delete line).
class _LineCard extends StatelessWidget {
  const _LineCard({
    required this.entry,
    required this.rate,
    required this.onEdit,
    required this.onDelete,
  });
  final OutputEntry entry;
  final double? rate;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final e = entry;
    final muted = t.bodySmall?.copyWith(color: Brand.muted);
    final warn = t.bodySmall?.copyWith(
      color: context.statusColors.pendingFg,
      fontWeight: FontWeight.w700,
    );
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
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Brand.border.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  e.operation,
                  style: t.titleSmall?.copyWith(
                    color: Brand.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (onEdit != null)
                PopupMenuButton<String>(
                  tooltip: l10n.lineActions(e.operation),
                  icon: const Icon(Icons.more_horiz, color: Brand.muted),
                  onSelected: (v) => v == 'edit' ? onEdit!() : onDelete!(),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'edit', child: Text(l10n.editLine)),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        l10n.deleteLine,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                )
              else
                const SizedBox(height: 40),
            ],
          ),
          Text(e.style, style: muted),
          const Divider(height: 16),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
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
          ),
          for (final n in reviewNotes(l10n, e))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(n, style: warn),
            ),
        ],
      ),
    );
  }
}

/// "Mark request as paid?" – full amount, Cash/GCash (from the profile,
/// can be changed), the GCash number, an optional note. Cancel left (red
/// outline), Mark as paid right (navy).
Future<void> showMarkPaid(
  BuildContext context,
  WidgetRef ref, {
  required String requestId,
  required String me,
}) async {
  final l10n = AppLocalizations.of(context);
  final s = ref.read(adminControllerProvider);
  final catalog = ref.read(adminCatalogProvider);
  final r = s.request(requestId);
  final emp = s.employee(r.employeeId);
  final amount = formatPeso(r.total(catalog));
  var method = emp.method;
  var note = '';
  final ok = await confirmSideBySide(
    context,
    title: l10n.markPaidTitle,
    body: l10n.markPaidBody(amount, emp.name),
    confirmLabel: l10n.markAsPaid,
    extra: _PayChoices(
      employee: emp,
      initial: method,
      onMethod: (m) => method = m,
      onNote: (v) => note = v,
    ),
  );
  if (!ok || !context.mounted) return;
  final paid = await ref
      .read(adminControllerProvider.notifier)
      .markPaid(requestId: requestId, method: method, note: note, me: me);
  if (paid && context.mounted) {
    ref
        .read(toastProvider.notifier)
        .show((l10n) => l10n.paidSuccess(amount, emp.name));
  }
}

class _PayChoices extends StatefulWidget {
  const _PayChoices({
    required this.employee,
    required this.initial,
    required this.onMethod,
    required this.onNote,
  });
  final AdminEmployee employee;
  final PayMethod initial;
  final ValueChanged<PayMethod> onMethod;
  final ValueChanged<String> onNote;

  @override
  State<_PayChoices> createState() => _PayChoicesState();
}

class _PayChoicesState extends State<_PayChoices> {
  late PayMethod _method = widget.initial;

  /// Owned here, so it lives exactly as long as the pop-up (it is still
  /// shown while the pop-up animates closed).
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Text(l10n.paymentMethodLabel, style: t.labelLarge),
        const SizedBox(height: 6),
        SegmentedButton<PayMethod>(
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
          segments: [
            ButtonSegment(value: PayMethod.cash, label: Text(l10n.paymentCash)),
            ButtonSegment(
              value: PayMethod.gcash,
              label: Text(l10n.paymentGcash),
            ),
          ],
          selected: {_method},
          onSelectionChanged: (v) {
            setState(() => _method = v.first);
            widget.onMethod(v.first);
          },
        ),
        if (_method == PayMethod.gcash) ...[
          const SizedBox(height: 6),
          Text(
            '${l10n.gcashLabel}: ${widget.employee.gcashNo ?? l10n.notSet}',
            style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
        const SizedBox(height: 14),
        TextField(
          controller: _note,
          onChanged: widget.onNote,
          maxLength: FieldLimits.payNote,
          buildCounter: nearLimitCounter,
          decoration: InputDecoration(
            labelText: l10n.noteOptional,
            hintText: l10n.noteHint,
          ),
        ),
      ],
    );
  }
}
