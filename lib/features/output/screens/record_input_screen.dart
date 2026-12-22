import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/data/models.dart';
import '../data/output_models.dart';
import '../output_controller.dart';
import '../widgets/output_widgets.dart';

/// Record Input (Module 2, GPT's "Your Output – Daily Recording" draft):
/// Time in → Add output (as often as needed, editable) → Time out. Time out
/// saves and locks the day in the employee's record; asking to be paid is
/// on the Payment tab (Ken, 2026-12-19).
///
/// Buttons (HCI rule, one main button per screen): the pinned main button is
/// the next everyday step – "Time in" before work, then "Add output". "Time
/// out" ends the day, so it sits apart in the day card as an outlined
/// button and always asks first (no accidental time out).
class RecordInputScreen extends ConsumerWidget {
  const RecordInputScreen({
    super.key,
    required this.profile,
    required this.navigationBar,
  });
  final Profile profile;
  final Widget navigationBar;

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    OutputEntry? entry,
  }) async {
    final s = ref.read(outputControllerProvider);
    final result = await showEntryForm(
      context,
      catalog: s.pickCatalog(profile.jobRoleName),
      entry: entry,
      lastStyle: s.lastStyle,
      recentStyles: s.recentStyles,
      recentOperations: s.recentOperations,
    );
    final c = ref.read(outputControllerProvider.notifier);
    switch (result) {
      case EntrySaved(:final style, :final operation, :final pieces):
        c.saveEntry(
          id: entry?.id,
          style: style,
          operation: operation,
          pieces: pieces,
        );
      case EntryDeleted():
        if (entry != null) c.deleteEntry(entry.id);
      case null:
        break;
    }
  }

  Future<void> _timeOut(BuildContext context, WidgetRef ref) async {
    final day = ref.read(outputControllerProvider).today;
    final String? reason;
    if (day.entries.isEmpty) {
      reason = await showDialog<String>(
        context: context,
        builder: (_) => const _ZeroOutputDialog(),
      );
      if (reason == null) return;
    } else {
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) => _TimeOutDialog(day: day),
      );
      if (ok != true) return;
      reason = null;
    }
    await ref
        .read(outputControllerProvider.notifier)
        .timeOut(zeroReason: reason);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(outputControllerProvider);
    final day = s.today;
    final c = ref.read(outputControllerProvider.notifier);
    // Ken (M2-20): once Dina pays today's output, Record Input is clear –
    // the paid lines are in History and the balance is 0.
    final paid = day.status == DayStatus.paid;
    final entries = paid ? const <OutputEntry>[] : day.entries;

    final Widget? primary = day.status == DayStatus.notStarted
        ? MainButton(
            // Before 5:00 AM the button says when Time in opens (Ken).
            label: c.timeInOpen ? l10n.timeIn : l10n.timeInOpensAt5,
            busy: s.loading,
            onPressed: c.timeIn,
          )
        : null;
    // Add output: a round plus button (Ken, 2026-12-19).
    final Widget? addButton = day.status == DayStatus.recording
        ? RoundActionButton(
            icon: Icons.add,
            tooltip: l10n.addOutput,
            onPressed: s.submitting ? null : () => _openForm(context, ref),
          )
        : null;

    final hint = switch (day.status) {
      DayStatus.notStarted => l10n.recordStartHint,
      DayStatus.recording => l10n.recordingHint,
      DayStatus.paid => l10n.dayPaidHint,
      _ => l10n.daySubmittedHint,
    };

    return ScreenFrame(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        leading: const Padding(
          padding: EdgeInsets.all(8),
          child: AppLogo(height: 32),
        ),
        // Dina's changes (real time) – also here (Ken, 2026-12-20).
        actions: [NoticesButton(count: s.unreadNotices)],
      ),
      bottomNavigationBar: navigationBar,
      header: Text(
        l10n.homeHello(profile.fullName),
        style: t.bodyMedium?.copyWith(color: Brand.muted),
      ),
      title: l10n.navRecordInput,
      subtitle: l10n.todayDate(formatDay(context, day.date)),
      primary: primary,
      floatingActionButton: addButton,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoadProblem(show: s.loadError, onRetry: c.refresh),
          _DayCard(
            day: day,
            submitting: s.submitting,
            onTimeOut: () => _timeOut(context, ref),
          ),
          // Saved on the phone, sent when the internet is back (offline).
          if (s.pendingCount > 0) ...[
            const SizedBox(height: 12),
            NoticeBox(
              l10n.waitingToSync(s.pendingCount),
              icon: Icons.cloud_upload_outlined,
            ),
          ],
          if (day.status != DayStatus.notStarted &&
              day.status != DayStatus.recording) ...[
            const SizedBox(height: 12),
            NoticeBox(
              paid
                  ? l10n.todayPaidNote
                  : day.entries.isEmpty
                  ? '${l10n.submittedZeroReceipt(formatTime(context, day.timeOut!))}\n${l10n.zeroReasonLabel}: ${zeroReasonText(l10n, day.zeroReason ?? '')}'
                  : l10n.submittedReceipt(formatTime(context, day.timeOut!)),
              kind: BadgeKind.ok,
            ),
          ],
          const SizedBox(height: 20),
          SectionHeading(
            l10n.todaysOutput,
            trailing: l10n.entryCount(entries.length),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: entries.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Text(
                        l10n.noOutputYet,
                        textAlign: TextAlign.center,
                        style: t.bodyMedium?.copyWith(color: Brand.muted),
                      ),
                    )
                  : Column(
                      children: [
                        for (final (i, e) in entries.indexed) ...[
                          if (i > 0) const Divider(height: 1),
                          EntryTile(
                            entry: e,
                            onEdit: day.isEditable && !s.submitting
                                ? () => _openForm(context, ref, entry: e)
                                : null,
                          ),
                        ],
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Text(hint, style: t.bodySmall?.copyWith(color: Brand.muted)),
          if (s.isSample) ...[
            const SizedBox(height: 16),
            NoticeBox(l10n.sampleDataNote, icon: Icons.science_outlined),
          ],
        ],
      ),
    );
  }
}

/// Today's session: state, status badge, times and the Time out button.
class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.day,
    required this.submitting,
    required this.onTimeOut,
  });
  final WorkDay day;
  final bool submitting;
  final VoidCallback onTimeOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final title = switch (day.status) {
      DayStatus.notStarted => l10n.notTimedIn,
      DayStatus.recording => l10n.recordingToday,
      _ => l10n.daySubmitted,
    };
    final times = switch (day.status) {
      DayStatus.notStarted => l10n.notTimedInHelp,
      DayStatus.recording => l10n.timedInAt(formatTime(context, day.timeIn!)),
      _ => l10n.timeInOut(
        formatTime(context, day.timeIn!),
        formatTime(context, day.timeOut!),
      ),
    };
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
                    title,
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                DayStatusBadge(day.status),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.schedule, size: 18, color: Brand.muted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    times,
                    style: t.bodyMedium?.copyWith(color: Brand.muted),
                  ),
                ),
              ],
            ),
            if (day.status == DayStatus.recording) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: submitting
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      )
                    : const Icon(Icons.logout),
                label: Text(l10n.timeOutSubmit),
                onPressed: submitting ? null : onTimeOut,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Summary of the day before it is sent (Keep working | Time out & submit).
/// How many outputs the Time out pop-up shows before it scrolls (Ken: 10),
/// and the height of one output row.
const _visibleOutputs = 10;
const _outputRowHeight = 54.0;

class _TimeOutDialog extends StatelessWidget {
  const _TimeOutDialog({required this.day});
  final WorkDay day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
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
              Semantics(
                header: true,
                child: Text(
                  l10n.timeOutTitle,
                  style: t.titleLarge?.copyWith(
                    color: Brand.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(l10n.timeOutBody, style: t.bodyMedium),
              const SizedBox(height: 8),
              Text(
                l10n.entryCount(day.entries.length),
                style: t.labelLarge?.copyWith(color: Brand.muted),
              ),
              // Fixed size (Ken): room for about 10 outputs; more scroll.
              // On a short screen it gets smaller still and scrolls.
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: _visibleOutputs * _outputRowHeight,
                  ),
                  child: Scrollbar(
                    thumbVisibility: day.entries.length > _visibleOutputs,
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.only(right: 8),
                      children: [
                        for (final e in day.entries) EntryTile(entry: e),
                      ],
                    ),
                  ),
                ),
              ),
              if (day.entries.length > _visibleOutputs)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    l10n.scrollForMore,
                    style: t.bodySmall?.copyWith(color: Brand.muted),
                  ),
                ),
              const Divider(),
              Row(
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
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      autofocus: true,
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(l10n.keepWorking),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(l10n.submitShort),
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

/// Zero-output day: a reason is required and goes to Dina (Ken).
class _ZeroOutputDialog extends StatefulWidget {
  const _ZeroOutputDialog();

  @override
  State<_ZeroOutputDialog> createState() => _ZeroOutputDialogState();
}

class _ZeroOutputDialogState extends State<_ZeroOutputDialog> {
  final _reason = TextEditingController();
  bool _tried = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    if (_reason.text.trim().isEmpty) {
      setState(() => _tried = true);
      return;
    }
    Navigator.pop(context, _reason.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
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
                  l10n.zeroTitle,
                  style: t.titleLarge?.copyWith(
                    color: Brand.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(l10n.zeroBody, style: t.bodyMedium),
              const SizedBox(height: 14),
              TextField(
                controller: _reason,
                autofocus: true,
                minLines: 2,
                maxLines: 4,
                maxLength: FieldLimits.reason,
                buildCounter: nearLimitCounter,
                onChanged: (_) =>
                    _tried ? setState(() => _tried = false) : null,
                decoration: InputDecoration(
                  labelText: l10n.zeroReasonLabel,
                  hintText: l10n.zeroReasonHint,
                  errorText: _tried ? l10n.zeroReasonRequired : null,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.keepWorking),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: _submit,
                      child: Text(l10n.submitShort),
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
