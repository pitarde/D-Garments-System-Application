import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/connection/connection.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand_bar.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/output_models.dart';
import '../output_controller.dart';
import '../widgets/day_widgets.dart';
import '../widgets/output_widgets.dart';
import '../../../core/widgets/popups.dart';

/// Opens the notifications as a full page (Ken, M2-19: a list can grow long).
Future<void> showNotices(BuildContext context) =>
    openFullPage(context, const NoticesPage());

/// Dina's changes to this employee's output, newest first, grouped by the
/// date of the change (GPT's redesign, 2026-12-23). A long press starts
/// selecting: check boxes, Cancel, Select all and Delete, like a phone's
/// messages (Ken's picture).
class NoticesPage extends ConsumerStatefulWidget {
  const NoticesPage({super.key});

  @override
  ConsumerState<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends ConsumerState<NoticesPage> {
  /// The notices that were new when the page opened keep their dot while it
  /// is open, even though they are marked read on the server at once.
  late final Set<String> _newOnes = {
    for (final n in ref.read(outputControllerProvider).notices)
      if (!n.read) n.id,
  };

  /// The ticked notifications; null = not selecting.
  Set<String>? _selected;
  bool _deleting = false;

  void _toggle(String id) => setState(() {
    final s = _selected ??= {};
    if (!s.remove(id)) s.add(id);
  });

  Future<void> _delete(int count) async {
    final l10n = AppLocalizations.of(context);
    final ids = {...?_selected};
    final ok = await confirmAction(
      context,
      title: l10n.deleteNoticesTitle(count),
      body: l10n.deleteNoticesBody,
      confirmLabel: l10n.deleteLabel,
    );
    if (!ok || !mounted) return;
    setState(() => _deleting = true);
    final done = await ref
        .read(outputControllerProvider.notifier)
        .deleteNotices(ids);
    if (!mounted) return;
    setState(() {
      _deleting = false;
      if (done) _selected = null;
    });
    if (done) {
      ref
          .read(toastProvider.notifier)
          .show((l10n) => l10n.noticesDeleted(count));
    }
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(outputControllerProvider.notifier).markNoticesRead(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(outputControllerProvider);
    final notices = [...s.notices]..sort((a, b) => b.at.compareTo(a.at));
    final groups = <DateTime, List<OutputNotice>>{};
    for (final n in notices) {
      (groups[DateTime(n.at.year, n.at.month, n.at.day)] ??= []).add(n);
    }
    // Only what is still in the list (it can change in real time).
    final all = {for (final n in notices) n.id};
    final selected = _selected?.intersection(all);
    final selecting = selected != null;
    final everything = selecting && selected.length == all.length;
    return PopScope(
      // While selecting, the phone's Back only stops selecting.
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_deleting) setState(() => _selected = null);
      },
      child: ScreenFrame(
        redesigned: true,
        appBar: !selecting
            ? const CloseBar()
            : AppBar(
                toolbarHeight: 64,
                titleSpacing: 12,
                automaticallyImplyLeading: false,
                scrolledUnderElevation: 0,
                shape: const Border(bottom: BorderSide(color: Brand.line)),
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _BarButton(
                      l10n.cancel,
                      onPressed: _deleting
                          ? null
                          : () => setState(() => _selected = null),
                    ),
                    _BarButton(
                      everything ? l10n.unselectAll : l10n.selectAll,
                      onPressed: _deleting
                          ? null
                          : () => setState(
                              () => _selected = everything ? {} : {...all},
                            ),
                    ),
                  ],
                ),
              ),
        bottomNavigationBar: selecting
            ? _DeleteBar(
                busy: _deleting,
                onDelete: selected.isEmpty
                    ? null
                    : () => _delete(selected.length),
              )
            : null,
        title: selecting
            ? l10n.selectedCount(selected.length)
            : l10n.notifications,
        subtitle: l10n.noticesTitle,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LoadProblem(
              show: !s.hasData && !s.loading,
              onRetry: ref.read(outputControllerProvider.notifier).refresh,
            ),
            if (s.firstLoad)
              const Skeleton(heights: [80, 80, 80], radius: 15)
            else if (s.hasData && notices.isEmpty)
              EmptyCard(l10n.noticesNone),
            for (final (i, g) in groups.entries.indexed) ...[
              if (i > 0) const SizedBox(height: 20),
              Semantics(
                header: true,
                child: Text(
                  formatDay(context, g.key),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Brand.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Material(
                color: Colors.white,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: const BorderSide(color: Brand.line),
                ),
                child: Column(
                  children: [
                    for (final (j, n) in g.value.indexed) ...[
                      if (j > 0) const Divider(height: 1, color: Brand.line),
                      _NoticeRow(
                        notice: n,
                        isNew: _newOnes.contains(n.id),
                        selected: selected?.contains(n.id),
                        onToggle: _deleting ? null : () => _toggle(n.id),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Cancel / Select all in the top bar.
class _BarButton extends StatelessWidget {
  const _BarButton(this.text, {required this.onPressed});
  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Flexible(
    child: TextButton(
      style: TextButton.styleFrom(
        foregroundColor: Brand.tealInk,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      onPressed: onPressed,
      child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
  );
}

/// The white bar at the bottom while selecting: a red Delete.
class _DeleteBar extends StatelessWidget {
  const _DeleteBar({required this.busy, required this.onDelete});
  final bool busy;

  /// Null = nothing is ticked.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final color = onDelete == null ? Brand.muted : Brand.error;
    return Material(
      color: Colors.white,
      shape: const Border(top: BorderSide(color: Brand.line)),
      child: SafeArea(
        top: false,
        child: Semantics(
          button: true,
          enabled: onDelete != null && !busy,
          child: InkWell(
            onTap: busy ? null : onDelete,
            child: SizedBox(
              height: 72,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy)
                    SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: color,
                      ),
                    )
                  else
                    Icon(Icons.delete_outline, color: color),
                  const SizedBox(height: 4),
                  Text(
                    AppLocalizations.of(context).deleteLabel,
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _noticeTitle(AppLocalizations l10n, NoticeKind kind) => switch (kind) {
  NoticeKind.edited => l10n.outputUpdated,
  NoticeKind.added => l10n.outputLineAdded,
  NoticeKind.removed => l10n.outputLineRemoved,
};

class _NoticeRow extends StatelessWidget {
  const _NoticeRow({
    required this.notice,
    required this.isNew,
    required this.selected,
    required this.onToggle,
  });
  final OutputNotice notice;
  final bool isNew;

  /// Ticked or not while selecting; null = not selecting.
  final bool? selected;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final (icon, bg, fg) = switch (notice.kind) {
      NoticeKind.edited => (
        Icons.notifications_none,
        Brand.softBlue,
        Brand.navy,
      ),
      NoticeKind.added => (Icons.add, Brand.softTeal, Brand.tealInk),
      NoticeKind.removed => (
        Icons.remove,
        context.statusColors.pendingBg,
        context.statusColors.pendingFg,
      ),
    };
    return Semantics(
      checked: selected,
      child: InkWell(
        onLongPress: selected == null ? onToggle : null,
        onTap: selected != null
            ? onToggle
            : () => showRedesignPopup<void>(
                context,
                dismissible: true,
                list: true,
                child: _NoticePopup(notice: notice),
              ),
        child: ColoredBox(
          color: selected == true ? Brand.softTeal : Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 21, color: fg),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _noticeTitle(l10n, notice.kind),
                        style: t.titleSmall?.copyWith(
                          color: Brand.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      // Which day it is about, so rows can be told apart.
                      Text(
                        '${l10n.workday}: '
                        '${formatDay(context, notice.workDate)}',
                        style: t.bodyMedium?.copyWith(color: Brand.ink),
                      ),
                      Text(
                        '${notice.by} · ${formatTime(context, notice.at)}',
                        style: t.bodySmall?.copyWith(color: Brand.muted),
                      ),
                    ],
                  ),
                ),
                if (isNew)
                  Semantics(
                    label: l10n.newLabel,
                    child: Container(
                      key: const ValueKey('new-dot'),
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: const BoxDecoration(
                        color: Brand.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                if (selected == null)
                  const Icon(Icons.chevron_right, color: Brand.muted)
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      selected!
                          ? Icons.check_box
                          : Icons.check_box_outline_blank,
                      color: selected! ? Brand.teal : Brand.muted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One change: the work day, who and when. "See this work day" slides in
/// the day, where the change itself shows ("Changed 30 to 28" – Ken, M2-18).
class _NoticePopup extends ConsumerWidget {
  const _NoticePopup({required this.notice});
  final OutputNotice notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(outputControllerProvider);
    final day = s.allDays
        .where((d) => DateUtils.isSameDay(d.date, notice.workDate))
        .firstOrNull;

    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.bodyMedium?.copyWith(color: Brand.muted)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: t.bodyMedium?.copyWith(
                color: Brand.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    return DayDrillPopup(
      title: _noticeTitle(l10n, notice.kind),
      catalog: s.catalog,
      summary: (context, openDay, _) => SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                color: Brand.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  row(l10n.workday, formatDay(context, notice.workDate)),
                  const Divider(height: 1, color: Brand.line),
                  row(l10n.changedBy, notice.by),
                  const Divider(height: 1, color: Brand.line),
                  row(
                    l10n.updatedAt,
                    '${formatDay(context, notice.at)} · '
                    '${formatTime(context, notice.at)}',
                  ),
                ],
              ),
            ),
            if (day != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: TextButton(
                  onPressed: () => openDay(day),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: Text(l10n.seeWorkday)),
                      const Icon(Icons.chevron_right, size: 20),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
