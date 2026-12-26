import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/connection/connection.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand_bar.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/data/models.dart';
import '../data/output_models.dart';
import '../output_controller.dart';
import '../widgets/entry_form.dart';
import '../widgets/output_widgets.dart';
import '../../../core/widgets/popups.dart';

/// Record Input (GPT's redesign, 2026-12-22): Time in → Add output (as often
/// as needed, editable) → Time out. Time out saves and locks the day in the
/// employee's record; asking to be paid is on Your Output (Ken, 2026-12-19).
///
/// "Time in" sits in the day card and turns into "Time out" in the same place
/// (Ken, 2026-12-26); Time out ends the day, so it asks first. "Add output"
/// floats at the bottom right while the day is open.
class RecordInputScreen extends ConsumerStatefulWidget {
  const RecordInputScreen({
    super.key,
    required this.profile,
    required this.navigationBar,
  });
  final Profile profile;
  final Widget navigationBar;

  @override
  ConsumerState<RecordInputScreen> createState() => _RecordInputScreenState();
}

class _RecordInputScreenState extends ConsumerState<RecordInputScreen> {
  /// The person just pressed Time in or Time out: animate that change (not
  /// the ones that come from loading or from the server).
  bool _changingDay = false;

  /// The status whose card fades in.
  DayStatus? _arrived;

  /// The person just saved a line: find it, show it and fade it in.
  bool _savingLine = false;
  String? _changedLine;
  int _changes = 0;
  final _changedRow = GlobalKey();
  final _action = GlobalKey();

  OutputController get _c => ref.read(outputControllerProvider.notifier);

  void _announce(String text) => SemanticsService.sendAnnouncement(
    View.of(context),
    text,
    Directionality.of(context),
  );

  void _onChange(WorkDay? before, WorkDay now) {
    if (before == null) return;
    final l10n = AppLocalizations.of(context);
    if (_changingDay && before.status != now.status) {
      _changingDay = false;
      setState(() => _arrived = now.status);
      if (now.status == DayStatus.recording) {
        _announce(l10n.saidTimedIn);
      } else {
        // A short toast (Ken, 2026-12-23); screen readers read it too.
        final time = formatTime(context, now.timeOut!);
        ref.read(toastProvider.notifier).show((l10n) => l10n.daySavedAt(time));
      }
    }
    if (_savingLine) {
      final old = {for (final e in before.entries) e.id: (e.label, e.pieces)};
      for (final e in now.entries) {
        if (old[e.id] == (e.label, e.pieces)) continue;
        _savingLine = false;
        setState(() {
          _changedLine = e.id;
          _changes++;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) => _showChangedRow());
        break;
      }
    }
  }

  /// Scrolls only when the changed line is outside the screen or under the
  /// floating Add output button.
  void _showChangedRow() {
    final row = _changedRow.currentContext;
    if (row == null) return;
    for (final policy in const [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(row, alignmentPolicy: policy);
    }
    final line = row.findRenderObject();
    final button = _action.currentContext?.findRenderObject();
    if (line is! RenderBox || button is! RenderBox) return;
    final a = line.localToGlobal(Offset.zero) & line.size;
    final b = button.localToGlobal(Offset.zero) & button.size;
    if (!a.overlaps(b)) return; // e.g. beside it, on a phone held sideways
    final position = Scrollable.of(row).position;
    position.jumpTo(
      (position.pixels + a.bottom - b.top + 8).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
  }

  Future<void> _timeIn() async {
    _changingDay = true;
    await _c.timeIn();
    _changingDay = false;
  }

  Future<void> _openForm([OutputEntry? entry]) async {
    final s = ref.read(outputControllerProvider);
    final result = await showEntryForm(
      context,
      catalog: s.pickCatalog(widget.profile.jobRoleName),
      entry: entry,
      lastStyle: s.lastStyle,
    );
    if (!mounted) return;
    switch (result) {
      case EntrySaved(:final style, :final operation, :final pieces):
        _savingLine = true;
        final said = AppLocalizations.of(context);
        final saving = _c.saveEntry(
          id: entry?.id,
          style: style,
          operation: operation,
          pieces: pieces,
        );
        _announce(
          entry == null ? said.saidOutputSaved : said.saidOutputUpdated,
        );
        await saving;
        _savingLine = false;
      case EntryDeleted():
        if (entry != null) await _c.deleteEntry(entry.id);
      case null:
        break;
    }
  }

  Future<void> _timeOut() async {
    final day = ref.read(outputControllerProvider).today;
    String? reason;
    if (day.entries.isEmpty) {
      reason = await showRedesignPopup<String>(
        context,
        sheet: true,
        child: const _ZeroOutputSheet(),
      );
      if (reason == null) return;
    } else {
      final ok = await showRedesignPopup<bool>(
        context,
        sheet: true,
        child: _TimeOutSheet(day: day),
      );
      if (ok != true) return;
    }
    if (!mounted) return;
    _changingDay = true;
    await _c.timeOut(zeroReason: reason);
    _changingDay = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final base = Theme.of(context);
    ref.listen(outputControllerProvider.select((s) => s.today), _onChange);
    final s = ref.watch(outputControllerProvider);
    final day = s.today;
    final started = day.status != DayStatus.notStarted;
    final recording = day.status == DayStatus.recording;
    // Ken (M2-20): once Dina pays today's output, Record Input is clear –
    // the paid lines are in History and the balance is 0.
    final paid = day.status == DayStatus.paid;
    final entries = paid ? const <OutputEntry>[] : day.entries;
    final animate = _arrived == day.status;

    final note = switch (day.status) {
      DayStatus.notStarted || DayStatus.recording => null,
      DayStatus.paid => l10n.dayPaidHint,
      _ => l10n.daySubmittedHint,
    };

    return ScreenFrame(
      redesigned: true,
      appBar: BrandBar(
        // Dina's changes (real time) – also here (Ken, 2026-12-20).
        action: NoticesButton(count: s.unreadNotices, round: true),
      ),
      bottomNavigationBar: widget.navigationBar,
      header: Text(
        l10n.homeHello(widget.profile.fullName),
        style: const TextStyle(
          color: Brand.muted,
          fontSize: 18,
          fontWeight: FontWeight.w500,
        ),
      ),
      title: l10n.navRecordInput,
      subtitle: l10n.todayDate(formatDay(context, day.date)),
      primary: !recording
          ? null
          : Theme(
              data: redesignTheme(base, buttonHeight: 52),
              child: _AddOutput(
                key: _action,
                animate: animate,
                onAdd: s.submitting ? null : _openForm,
              ),
            ),
      body: Theme(
        data: redesignTheme(base),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LoadProblem(show: s.loadError, onRetry: _c.refresh),
            // Not "Not timed in yet" before that is known.
            if (s.firstLoad)
              const Skeleton(heights: [154], radius: 18)
            else
              RiseIn(
                // The same card before and after Time in, so its button stays.
                key: ValueKey(('card', started && !recording)),
                play: animate && !recording,
                child: _DayCard(
                  day: day,
                  animate: animate,
                  busy: s.loading,
                  // Before 5:00 AM the button says when Time in opens (Ken).
                  timeInLabel: _c.timeInOpen
                      ? l10n.timeIn
                      : l10n.timeInOpensAt5,
                  onTimeIn: _timeIn,
                  onTimeOut: s.submitting ? null : _timeOut,
                ),
              ),
            if (paid) ...[
              const SizedBox(height: 10),
              NoticeBox(l10n.todayPaidNote, kind: BadgeKind.ok),
            ],
            const SizedBox(height: 22),
            SectionHeading(
              l10n.todaysOutput,
              trailing: s.firstLoad ? null : l10n.entryCount(entries.length),
            ),
            const SizedBox(height: 9),
            if (s.firstLoad)
              const Skeleton(heights: [66], radius: 16)
            else
              _WhiteCard(
                child: entries.isEmpty
                    ? _NoOutput(status: day.status)
                    : Column(
                        children: [
                          _OutputRow.head(l10n, editable: recording),
                          for (final e in entries) ...[
                            const Divider(height: 1, color: Brand.line),
                            _row(e, recording, recording && !s.submitting),
                          ],
                        ],
                      ),
              ),
            if (note != null) ...[
              const SizedBox(height: 10),
              Text(
                note,
                style: base.textTheme.bodySmall?.copyWith(color: Brand.muted),
              ),
            ],
            if (s.isSample) ...[
              const SizedBox(height: 16),
              NoticeBox(l10n.sampleDataNote, icon: Icons.science_outlined),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(OutputEntry e, bool recording, bool canEdit) {
    final changed = e.id == _changedLine;
    final row = RiseIn(
      key: ValueKey((e.id, changed ? _changes : 0)),
      play: changed,
      distance: 8,
      from: 0,
      duration: const Duration(milliseconds: 300),
      child: _OutputRow.entry(
        AppLocalizations.of(context),
        e,
        editable: recording,
        onEdit: canEdit ? () => _openForm(e) : null,
      ),
    );
    return changed ? KeyedSubtree(key: _changedRow, child: row) : row;
  }
}

/// One row of today's output as a table (Ken, 2026-12-24): Style | Operation |
/// Pieces, and a pencil (Edit) while the day is open. The heading row has the same
/// columns, so everything lines up; long names wrap.
class _OutputRow extends StatelessWidget {
  const _OutputRow._({
    required this.style,
    required this.operation,
    required this.pieces,
    required this.editable,
    this.piecesLabel,
    this.head = false,
    this.onEdit,
  });

  _OutputRow.head(AppLocalizations l10n, {required bool editable})
    : this._(
        style: l10n.styleLabel,
        operation: l10n.operationLabel,
        pieces: l10n.colPieces,
        editable: editable,
        head: true,
      );

  _OutputRow.entry(
    AppLocalizations l10n,
    OutputEntry e, {
    required bool editable,
    VoidCallback? onEdit,
  }) : this._(
         style: e.style,
         operation: e.operation,
         pieces: '${e.pieces}',
         piecesLabel: l10n.piecesCount(e.pieces),
         editable: editable,
         onEdit: onEdit,
       );

  final String style, operation, pieces;

  /// What screen readers say: "12 pieces" instead of "12".
  final String? piecesLabel;

  /// Keeps the Edit column, also in the heading and while sending.
  final bool editable;
  final bool head;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    // Like the other tables: very large text would squeeze the names.
    maxScaleFactor: 1.2,
    child: Builder(builder: _row),
  );

  Widget _row(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    // The heading has the navy of the bottom bar (Ken, 2026-12-24).
    final text = head
        ? tableTitleStyle
        : t.bodyMedium?.copyWith(
            color: Brand.navy,
            fontWeight: FontWeight.w800,
          );
    // A title stays on one line, smaller when a column is very narrow.
    Widget cell(String s, {String? label}) {
      final w = Text(s, semanticsLabel: label, style: text, softWrap: !head);
      return head
          ? FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: w,
            )
          : w;
    }

    return Container(
      color: head ? Brand.navy : null,
      constraints: BoxConstraints(minHeight: head ? 44 : 54),
      padding: EdgeInsets.fromLTRB(12, 4, editable ? 0 : 8, 4),
      child: Row(
        children: [
          Expanded(flex: 10, child: cell(style)),
          const SizedBox(width: 6),
          Expanded(flex: 11, child: cell(operation)),
          const SizedBox(width: 6),
          SizedBox(
            width: MediaQuery.textScalerOf(context).scale(52),
            child: cell(pieces, label: piecesLabel),
          ),
          if (editable)
            SizedBox(
              width: 48,
              child: onEdit == null
                  ? null
                  : IconButton(
                      tooltip: '${l10n.editEntry} $operation',
                      color: Brand.tealInk,
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      onPressed: onEdit,
                    ),
            ),
        ],
      ),
    );
  }
}

/// White card of the redesign: thin line, 16 dp corners.
class _WhiteCard extends StatelessWidget {
  const _WhiteCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Brand.line),
    ),
    child: child,
  );
}

class _NoOutput extends StatelessWidget {
  const _NoOutput({required this.status});
  final DayStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final detail = switch (status) {
      DayStatus.notStarted => null, // the day card says to time in
      DayStatus.recording => l10n.emptyRecording,
      DayStatus.paid => null, // the green note says where it went
      _ => l10n.emptyDaySaved,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 24),
      child: Column(
        children: [
          Text(
            l10n.emptyOutputTitle,
            textAlign: TextAlign.center,
            style: t.titleSmall?.copyWith(
              color: Brand.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (detail != null) ...[
            const SizedBox(height: 4),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: t.bodyMedium?.copyWith(color: Brand.muted),
            ),
          ],
        ],
      ),
    );
  }
}

/// Today's session: state, status badge, times and the button that times in
/// and then out. Soft blue until the day is saved, then white.
class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.day,
    required this.animate,
    required this.busy,
    required this.timeInLabel,
    required this.onTimeIn,
    required this.onTimeOut,
  });
  final WorkDay day;
  final bool animate, busy;
  final String timeInLabel;
  final VoidCallback onTimeIn;
  final VoidCallback? onTimeOut;

  /// Title, badge and times as they are in [status].
  Widget _head(BuildContext context, DayStatus status) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final timeIn = formatTime(context, day.timeIn ?? day.date);
    final title = switch (status) {
      DayStatus.notStarted => l10n.notTimedIn,
      DayStatus.recording => l10n.recordingToday,
      _ => l10n.daySubmitted,
    };
    final times = switch (status) {
      DayStatus.notStarted => l10n.notTimedInHelp,
      DayStatus.recording => l10n.timedInAt(timeIn),
      _ => l10n.timeInOut(timeIn, formatTime(context, day.timeOut!)),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The badge moves under the title when both don't fit.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            Text(
              title,
              style: t.titleMedium?.copyWith(
                color: Brand.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
            // Before Time in the title already says it.
            if (status != DayStatus.notStarted) DayStatusBadge(status),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.schedule, size: 18, color: Brand.muted),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                times,
                style: t.bodyMedium?.copyWith(color: Brand.muted),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final recording = day.status == DayStatus.recording;
    final open = recording || day.status == DayStatus.notStarted;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: open ? Brand.softBlue : Colors.white,
        border: Border.all(color: open ? Brand.softBlueLine : Brand.line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (open)
            RiseIn(
              key: ValueKey(day.status),
              play: animate && recording,
              // As tall as the taller of the two, so the button under it
              // stays in the same place in every language and text size.
              child: IndexedStack(
                index: recording ? 1 : 0,
                sizing: StackFit.passthrough,
                children: [
                  _head(context, DayStatus.notStarted),
                  _head(context, DayStatus.recording),
                ],
              ),
            )
          else
            _head(context, day.status),
          if (open) ...[
            const SizedBox(height: 14),
            _DayButton(
              recording: recording,
              animate: animate,
              busy: busy,
              timeInLabel: timeInLabel,
              onTimeIn: onTimeIn,
              onTimeOut: onTimeOut,
            ),
          ],
        ],
      ),
    );
  }
}

/// One button for the whole day (Ken, 2026-12-26): "Time in" turns into "Time
/// out" without moving. The old label leaves upward while the new one rises
/// (0.4 s); until then it takes no taps, so a double tap on Time in never
/// opens Time out.
class _DayButton extends StatefulWidget {
  const _DayButton({
    required this.recording,
    required this.animate,
    required this.busy,
    required this.timeInLabel,
    required this.onTimeIn,
    required this.onTimeOut,
  });
  final bool recording, animate, busy;
  final String timeInLabel;
  final VoidCallback onTimeIn;
  final VoidCallback? onTimeOut;

  @override
  State<_DayButton> createState() => _DayButtonState();
}

class _DayButtonState extends State<_DayButton>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
    value: 1,
  );

  /// What the button said before the change.
  String _before = '';

  @override
  void didUpdateWidget(_DayButton old) {
    super.didUpdateWidget(old);
    if (widget.recording &&
        !old.recording &&
        widget.animate &&
        !noMotion(context)) {
      _before = old.timeInLabel;
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _label(String text, double opacity, double dy) => Opacity(
    opacity: opacity,
    child: Transform.translate(
      offset: Offset(0, dy),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (!widget.recording) {
      return MainButton(
        label: widget.timeInLabel,
        busy: widget.busy,
        onPressed: widget.onTimeIn,
      );
    }
    final timeOut = AppLocalizations.of(context).timeOutSubmit;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) {
        final moving = _c.isAnimating;
        final out = Curves.easeIn.transform((_c.value / .4).clamp(0.0, 1.0));
        final into = Curves.easeOut.transform(
          ((_c.value - .3) / .7).clamp(0.0, 1.0),
        );
        return IgnorePointer(
          ignoring: moving,
          child: FilledButton(
            onPressed: widget.onTimeOut,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (moving && out < 1)
                  ExcludeSemantics(child: _label(_before, 1 - out, -8 * out)),
                _label(timeOut, into, 8 * (1 - into)),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// "+ Add output" at the bottom right while the day is open; it rises in
/// right after Time in.
class _AddOutput extends StatelessWidget {
  const _AddOutput({super.key, required this.animate, required this.onAdd});
  final bool animate;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    heightFactor: 1,
    child: RiseIn(
      play: animate,
      from: 0,
      distance: 12,
      duration: const Duration(milliseconds: 300),
      child: FilledButton(
        style: compactActionStyle,
        onPressed: onAdd,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add, size: 20),
            const SizedBox(width: 6),
            Flexible(child: Text(AppLocalizations.of(context).addOutput)),
          ],
        ),
      ),
    ),
  );
}

/// The Time out sheet is as tall as its outputs, up to about five; with more
/// the size stays and they scroll (Ken, 2026-12-24).
const _outputsMaxHeight = 270.0;

/// Summary of the day before it is saved (Keep working | Time out).
class _TimeOutSheet extends StatefulWidget {
  const _TimeOutSheet({required this.day});
  final WorkDay day;

  @override
  State<_TimeOutSheet> createState() => _TimeOutSheetState();
}

class _TimeOutSheetState extends State<_TimeOutSheet> {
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PopupHeader(l10n.timeOutTitle, sheet: true),
          const SizedBox(height: 4),
          Text(
            l10n.timeOutBody,
            style: t.bodyMedium?.copyWith(color: Brand.muted),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.entryCount(day.entries.length),
            style: t.labelLarge?.copyWith(color: Brand.muted),
          ),
          // On a phone held sideways it gets smaller to fit.
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: _outputsMaxHeight),
              child: Scrollbar(
                controller: _scroll,
                thumbVisibility: true,
                child: ListView(
                  controller: _scroll,
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(right: 12),
                  children: [for (final e in day.entries) EntryTile(entry: e)],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TotalBox(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.totalLabel,
                      style: t.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    l10n.piecesCount(day.totalPieces),
                    style: t.titleSmall?.copyWith(
                      color: Brand.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          PopupActions(
            cancelLabel: l10n.keepWorking,
            label: l10n.timeOutSubmit,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
  }
}

/// Zero-output day: a reason is required and goes to Dina (Ken).
class _ZeroOutputSheet extends StatefulWidget {
  const _ZeroOutputSheet();

  @override
  State<_ZeroOutputSheet> createState() => _ZeroOutputSheetState();
}

class _ZeroOutputSheetState extends State<_ZeroOutputSheet> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final reason = _reason.text.trim();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PopupHeader(l10n.zeroTitle, sheet: true),
          const SizedBox(height: 4),
          Text(
            l10n.zeroBody,
            style: t.bodyMedium?.copyWith(color: Brand.muted),
          ),
          const SizedBox(height: 12),
          ExcludeSemantics(
            child: Text(
              l10n.zeroReasonLabel,
              style: const TextStyle(
                color: Brand.navy,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Semantics(
            label: l10n.zeroReasonLabel,
            child: TextField(
              controller: _reason,
              minLines: 3,
              maxLines: 4,
              maxLength: FieldLimits.reason,
              buildCounter: nearLimitCounter,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(hintText: l10n.zeroReasonHint),
            ),
          ),
          const SizedBox(height: 16),
          PopupActions(
            cancelLabel: l10n.keepWorking,
            label: l10n.submitShort,
            onPressed: reason.isEmpty
                ? null
                : () => Navigator.pop(context, reason),
          ),
        ],
      ),
    );
  }
}
