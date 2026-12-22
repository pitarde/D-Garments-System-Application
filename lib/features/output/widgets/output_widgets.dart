import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/output_models.dart';
import '../output_controller.dart';
import 'day_widgets.dart';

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

/// "Dec 15 – 21" for the Monday–Sunday payroll week.
String formatWeek(BuildContext context, DateTime monday) {
  final sunday = monday.add(const Duration(days: 6));
  final f = DateFormat.MMMd(_tag(context));
  return '${f.format(monday)} – ${f.format(sunday)}';
}

/// Monday of the payroll week that holds [d] (week = Monday–Sunday).
DateTime mondayOf(DateTime d) =>
    DateTime(d.year, d.month, d.day).subtract(Duration(days: d.weekday - 1));

// ---------------------------------------------------------------- status

String dayStatusText(AppLocalizations l10n, DayStatus s) => switch (s) {
  DayStatus.notStarted => l10n.statusNotStarted,
  DayStatus.recording => l10n.statusRecording,
  DayStatus.recorded => l10n.statusRecorded,
  DayStatus.awaiting => l10n.statusAwaitingDina,
  DayStatus.paid => l10n.statusPaid,
};

class DayStatusBadge extends StatelessWidget {
  const DayStatusBadge(this.status, {super.key});
  final DayStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StatusBadge(
      dayStatusText(l10n, status),
      kind: switch (status) {
        DayStatus.notStarted ||
        DayStatus.recording ||
        DayStatus.recorded => BadgeKind.info,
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
            style: t.titleSmall?.copyWith(color: Brand.navy),
          ),
          if (onEdit != null)
            TextButton(
              onPressed: onEdit,
              style: TextButton.styleFrom(minimumSize: const Size(56, 48)),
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

// --------------------------------------------------------- Add / Edit form

/// What the Add / Edit output form returns.
sealed class EntryFormResult {
  const EntryFormResult();
}

class EntrySaved extends EntryFormResult {
  const EntrySaved(this.style, this.operation, this.pieces);
  final String style, operation;
  final int pieces;
}

class EntryDeleted extends EntryFormResult {
  const EntryDeleted();
}

/// Opens the Add output (or Edit output, when [entry] is given) form.
Future<EntryFormResult?> showEntryForm(
  BuildContext context, {
  required OutputCatalog catalog,
  OutputEntry? entry,
  String? lastStyle,
  required List<String> recentStyles,
  required List<String> recentOperations,
  String? title,
  String? note,
  bool allowDelete = true,
}) => showDialog<EntryFormResult>(
  context: context,
  builder: (_) => _EntryFormDialog(
    catalog: catalog,
    entry: entry,
    style: entry?.style ?? lastStyle,
    recentStyles: recentStyles,
    recentOperations: recentOperations,
    title: title,
    note: note,
    allowDelete: allowDelete,
  ),
);

class _EntryFormDialog extends StatefulWidget {
  const _EntryFormDialog({
    required this.catalog,
    required this.entry,
    required this.style,
    required this.recentStyles,
    required this.recentOperations,
    this.title,
    this.note,
    this.allowDelete = true,
  });
  final OutputCatalog catalog;
  final OutputEntry? entry;
  final String? style;
  final List<String> recentStyles;
  final List<String> recentOperations;

  /// Replaces "Add output" / "Edit output" (Dina's review uses its own).
  final String? title;

  /// A short line under the title (e.g. "The employee will see this").
  final String? note;

  /// Dina deletes from the line's menu instead, so her form hides it.
  final bool allowDelete;

  @override
  State<_EntryFormDialog> createState() => _EntryFormDialogState();
}

class _EntryFormDialogState extends State<_EntryFormDialog> {
  late String? _style = widget.style;
  late String? _operation = widget.entry?.operation;
  late final _pieces = TextEditingController(
    text: widget.entry == null ? '' : '${widget.entry!.pieces}',
  );
  bool _tried = false;

  @override
  void dispose() {
    _pieces.dispose();
    super.dispose();
  }

  int? get _piecesValue {
    final n = int.tryParse(_pieces.text.trim());
    return n != null && n > 0 ? n : null;
  }

  Future<void> _pickStyle() async {
    final l10n = AppLocalizations.of(context);
    final picked = await showSearchPicker(
      context,
      title: l10n.chooseStyle,
      options: widget.catalog.styleNames,
      recent: widget.recentStyles,
      allHeading: l10n.pickerAllStyles,
      emptyText: l10n.pickerNoMatch,
    );
    if (picked == null || picked == _style) return;
    setState(() {
      _style = picked;
      _operation = null; // operations belong to a style
    });
  }

  Future<void> _pickOperation() async {
    final l10n = AppLocalizations.of(context);
    if (_style == null) return _pickStyle();
    final picked = await showSearchPicker(
      context,
      title: l10n.chooseOperation,
      help: l10n.pickerOperationsFor(_style!),
      options: widget.catalog.operationsFor(_style),
      recent: widget.recentOperations,
      allHeading: l10n.pickerAllOperations,
      emptyText: l10n.pickerNoMatch,
      noOptionsText: l10n.pickerNoOperations,
    );
    if (picked != null) setState(() => _operation = picked);
  }

  void _save() {
    setState(() => _tried = true);
    final pieces = _piecesValue;
    if (_style == null || _operation == null || pieces == null) return;
    Navigator.pop(context, EntrySaved(_style!, _operation!, pieces));
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final e = widget.entry!;
    final ok = await confirmAction(
      context,
      title: l10n.deleteEntryTitle,
      body: l10n.deleteEntryBody(e.operation, l10n.piecesCount(e.pieces)),
      confirmLabel: l10n.deleteEntry,
    );
    if (ok && mounted) Navigator.pop(context, const EntryDeleted());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final editing = widget.entry != null;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  widget.title ?? (editing ? l10n.editOutput : l10n.addOutput),
                  style: t.titleLarge?.copyWith(
                    color: Brand.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (widget.note != null) ...[
                const SizedBox(height: 6),
                Text(
                  widget.note!,
                  style: t.bodySmall?.copyWith(color: Brand.muted),
                ),
              ],
              const SizedBox(height: 16),
              // Style first, then the operation done (Ken: no boss).
              _PickerField(
                label: l10n.styleLabel,
                value: _style,
                placeholder: l10n.chooseStyle,
                error: _tried && _style == null ? l10n.chooseStyle : null,
                onTap: _pickStyle,
              ),
              const SizedBox(height: 14),
              _PickerField(
                label: l10n.operationLabel,
                value: _operation,
                placeholder: _style == null
                    ? l10n.chooseStyleFirst
                    : l10n.chooseOperation,
                error: _tried && _operation == null
                    ? l10n.chooseOperation
                    : null,
                onTap: _pickOperation,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _pieces,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 5,
                buildCounter: nearLimitCounter,
                textInputAction: TextInputAction.done,
                onChanged: (_) => _tried ? setState(() {}) : null,
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  labelText: l10n.piecesLabel,
                  hintText: l10n.piecesHint,
                  errorText: _tried && _piecesValue == null
                      ? l10n.piecesInvalid
                      : null,
                ),
              ),
              if (editing && widget.allowDelete)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                      minimumSize: const Size(48, 48),
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l10n.deleteEntry),
                    onPressed: _delete,
                  ),
                ),
              const SizedBox(height: 12),
              // HCI rule: Cancel on the left, the main action on the right.
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: _save,
                      child: Text(l10n.saveOutput),
                    ),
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

/// Looks like a text field; tapping opens the searchable picker.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
    this.error,
  });
  final String label;
  final String? value;
  final String placeholder;
  final String? error;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '$label: ${value ?? placeholder}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          isEmpty: false,
          decoration: InputDecoration(
            labelText: label,
            errorText: error,
            suffixIcon: const Icon(Icons.search),
          ),
          child: Text(
            value ?? placeholder,
            style: value == null
                ? t.bodyLarge?.copyWith(color: Brand.muted)
                : t.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------- search picker

/// A searchable list (the style list will be long – no long dropdown).
/// Recent choices come first; typing filters the whole list.
Future<String?> showSearchPicker(
  BuildContext context, {
  required String title,
  String? help,
  required List<String> options,
  required List<String> recent,
  required String allHeading,
  required String emptyText,
  String? noOptionsText,
}) => showDialog<String>(
  context: context,
  builder: (_) => _SearchPicker(
    title: title,
    help: help,
    options: options,
    recent: recent.where(options.contains).toList(),
    allHeading: allHeading,
    emptyText: emptyText,
    noOptionsText: noOptionsText ?? emptyText,
  ),
);

class _SearchPicker extends StatefulWidget {
  const _SearchPicker({
    required this.title,
    required this.help,
    required this.options,
    required this.recent,
    required this.allHeading,
    required this.emptyText,
    required this.noOptionsText,
  });
  final String title;
  final String? help;
  final List<String> options;
  final List<String> recent;
  final String allHeading;
  final String emptyText;
  final String noOptionsText;

  @override
  State<_SearchPicker> createState() => _SearchPickerState();
}

class _SearchPickerState extends State<_SearchPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final q = _query.trim().toLowerCase();
    final matches = widget.options
        .where((o) => o.toLowerCase().contains(q))
        .toList();
    final showRecent = q.isEmpty && widget.recent.isNotEmpty;

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
      child: Text(
        text.toUpperCase(),
        style: t.labelSmall?.copyWith(
          color: Brand.muted,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
    );
    Widget choice(String o) => ListTile(
      title: Text(o),
      minTileHeight: 48,
      shape: const Border(bottom: BorderSide(color: Color(0xFFEDF1F4))),
      onTap: () => Navigator.pop(context, o),
    );

    final height = MediaQuery.sizeOf(context).height;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: kContentMaxWidth,
          maxHeight: height * 0.85,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  widget.title,
                  style: t.titleLarge?.copyWith(
                    color: Brand.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (widget.help != null) ...[
                const SizedBox(height: 4),
                Text(
                  widget.help!,
                  style: t.bodyMedium?.copyWith(color: Brand.muted),
                ),
              ],
              const SizedBox(height: 12),
              if (widget.options.isNotEmpty)
                TextField(
                  autofocus: false,
                  maxLength: FieldLimits.search,
                  buildCounter: nearLimitCounter,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    labelText: l10n.searchLabel,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              Flexible(
                child: widget.options.isEmpty || matches.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          widget.options.isEmpty
                              ? widget.noOptionsText
                              : widget.emptyText,
                          textAlign: TextAlign.center,
                          style: t.bodyMedium?.copyWith(color: Brand.muted),
                        ),
                      )
                    : ListView(
                        shrinkWrap: true,
                        children: [
                          if (showRecent) ...[
                            heading(l10n.pickerRecent),
                            for (final o in widget.recent) choice(o),
                          ],
                          if (q.isEmpty) heading(widget.allHeading),
                          for (final o in matches) choice(o),
                        ],
                      ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
              ),
            ],
          ),
        ),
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
/// shows "Rate pending" – never a made-up amount.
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
    final cell = t.bodyMedium;
    final bold = t.bodyMedium?.copyWith(
      fontWeight: FontWeight.w800,
      color: Brand.navy,
    );
    final earnings = Earnings.of(entries, catalog);
    const line = BorderSide(color: Color(0xFFEDF1F4));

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
            pad(Text(l10n.operationLabel, style: small)),
            pad(Text(l10n.colPieces, style: small), right: true),
            pad(Text(l10n.colRate, style: small), right: true),
            pad(Text(l10n.colAmount, style: small), right: true),
          ],
        ),
        for (final e in entries)
          () {
            final rate = catalog.rateFor(e.style, e.operation);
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
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Brand.line, width: 2)),
          ),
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
  const NoticesButton({super.key, required this.count});
  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: count > 0 ? l10n.noticesButton(count) : l10n.noticesTitle,
      onPressed: () => showNotices(context, ref),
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

/// Opens the notifications as a full page that slides in from the right
/// (Ken, M2-19: a list can grow long). Close with the X or the phone's back.
Future<void> showNotices(BuildContext context, WidgetRef ref) =>
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, _, _) => const NoticesPage(),
        transitionsBuilder: (_, animation, _, child) => SlideTransition(
          position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            ),
          ),
          child: child,
        ),
      ),
    );

/// Dina's changes to this employee's output, newest first. Tapping one
/// opens that day's details, where the change is shown (Ken, M2-18).
class NoticesPage extends ConsumerStatefulWidget {
  const NoticesPage({super.key});

  @override
  ConsumerState<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends ConsumerState<NoticesPage> {
  /// The notices that were new when the page opened stay bold while it is
  /// open, even though they are marked read on the server at once.
  late final Set<String> _newOnes = {
    for (final n in ref.read(outputControllerProvider).notices)
      if (!n.read) n.id,
  };

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(outputControllerProvider.notifier).markNoticesRead(),
    );
  }

  void _open(OutputNotice n) {
    final s = ref.read(outputControllerProvider);
    final days = s.allDays
        .where(
          (d) =>
              d.date.year == n.workDate.year &&
              d.date.month == n.workDate.month &&
              d.date.day == n.workDate.day,
        )
        .toList();
    if (days.isEmpty) return;
    showDayDetails(context, day: days.first, catalog: s.catalog);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final notices = ref.watch(outputControllerProvider).notices;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: l10n.closeLabel,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Semantics(header: true, child: Text(l10n.noticesTitle)),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
            child: notices.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(20),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: NoticeBox(
                        l10n.noticesNone,
                        icon: Icons.notifications_none,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
                    itemCount: notices.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final n = notices[i];
                      final isNew = _newOnes.contains(n.id);
                      return ListTile(
                        minVerticalPadding: 12,
                        leading: Icon(
                          isNew
                              ? Icons.notifications_active
                              : Icons.notifications_none,
                          color: isNew
                              ? context.statusColors.pendingFg
                              : Brand.muted,
                        ),
                        title: Text(
                          switch (n.kind) {
                            NoticeKind.edited => l10n.noticeEdited,
                            NoticeKind.added => l10n.noticeAdded,
                            NoticeKind.removed => l10n.noticeRemoved,
                          }(n.by, formatDay(context, n.workDate)),
                          style: t.bodyMedium?.copyWith(
                            fontWeight: isNew
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                        subtitle: Text(
                          '${formatDay(context, n.at)} · '
                          '${formatTime(context, n.at)}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _open(n),
                      );
                    },
                  ),
          ),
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
