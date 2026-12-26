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
import '../widgets/day_widgets.dart';
import '../widgets/output_widgets.dart';
import '../../../core/widgets/popups.dart';
import '../widgets/request_payment.dart';

/// Your Output (GPT's redesign, 2026-12-23): this week's not-yet-paid
/// amount and what can be requested now, then the unpaid days, newest first,
/// with the Sort by menu (all statuses when the screen opens). Paid days are
/// in History. Tapping a day opens its details in a pop-up (Dina's changes
/// show only there). A missing rate shows "Pending".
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

class _YourOutputScreenState extends ConsumerState<YourOutputScreen> {
  /// Opening the screen always starts on all statuses (null).
  DayStatus? _filter;
  final _sortFocus = FocusNode();

  /// What the page shows while the Request payment pop-up is open, so the
  /// days change only after it has closed.
  OutputState? _held;

  /// The days of the request that was just sent.
  Set<String> _sent = const {};

  @override
  void dispose() {
    _sortFocus.dispose();
    super.dispose();
  }

  Future<void> _request() async {
    final before = ref.read(outputControllerProvider);
    setState(() => _held = before);
    final sent = await askForPayment(context);
    if (!mounted) return;
    setState(() {
      _held = null;
      if (!sent) return;
      _sent = {for (final d in before.requestableDays) ?d.id};
      // The days are Awaiting now: don't let the filter hide them.
      if (_filter != null) _filter = DayStatus.awaiting;
    });
    if (!sent) return;
    // A toast (Ken, 2026-12-23), like every other message.
    ref
        .read(toastProvider.notifier)
        .show((l10n) => '${l10n.paymentSentTitle}. ${l10n.paymentSentBody}');
    _sortFocus.requestFocus(); // the button is off now
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final base = Theme.of(context);
    final live = ref.watch(outputControllerProvider);
    final s = _held ?? live;
    final catalog = s.catalog;
    final days = s.allDays.where((d) => d.status != DayStatus.paid).toList();
    final shown = _filter == null
        ? days
        : days.where((d) => d.status == _filter).toList();
    final canRequest = s.openRequest == null && s.hasOutputToRequest;

    return ScreenFrame(
      redesigned: true,
      appBar: BrandBar(
        action: NoticesButton(count: s.unreadNotices, round: true),
      ),
      bottomNavigationBar: widget.navigationBar,
      title: l10n.navYourOutput,
      primary: Theme(
        data: redesignTheme(base),
        child: Align(
          alignment: Alignment.centerRight,
          heightFactor: 1,
          child: FilledButton.icon(
            style: compactActionStyle,
            icon: const Icon(Icons.payments_outlined, size: 20),
            label: Text(l10n.requestPayment),
            onPressed: canRequest ? _request : null,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoadProblem(
            show: s.loadError || (!s.hasData && !s.loading),
            onRetry: ref.read(outputControllerProvider.notifier).refresh,
          ),
          // Nothing read yet: no amount, and never "₱0.00".
          if (s.firstLoad) ...[
            const Skeleton(heights: [158], radius: 18),
            const SizedBox(height: 24),
            const Skeleton(heights: [82, 82, 82]),
          ],
          if (s.hasData) ...[
            _WeekCard(state: s, days: days, catalog: catalog),
            const SizedBox(height: 24),
          ],
          // Work recorded on this phone still shows without internet.
          if (s.hasData || (!s.loading && days.isNotEmpty)) ...[
            SectionHeading(
              l10n.workDays,
              trailing: l10n.dayCount(shown.length),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: SortMenu<DayStatus>(
                all: l10n.allStatuses,
                options: [
                  for (final f in const [
                    DayStatus.recording,
                    DayStatus.recorded,
                    DayStatus.awaiting,
                  ])
                    (f, dayStatusText(l10n, f, short: true)),
                ],
                value: _filter,
                focusNode: _sortFocus,
                onSelected: (f) {
                  setState(() => _filter = f);
                  SemanticsService.sendAnnouncement(
                    View.of(context),
                    l10n.dayCount(
                      f == null
                          ? days.length
                          : days.where((d) => d.status == f).length,
                    ),
                    Directionality.of(context),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            DayList(
              days: shown,
              catalog: catalog,
              changed: _sent,
              emptyText: _filter == null
                  ? l10n.noDaysYet
                  : l10n.noDaysForFilter,
            ),
          ],
          if (s.isSample) ...[
            const SizedBox(height: 16),
            NoticeBox(l10n.sampleDataNote, icon: Icons.science_outlined),
          ],
        ],
      ),
    );
  }
}

/// This Monday–Sunday week: what is not paid yet and the pieces, and how
/// much can be requested now (every timed-out unpaid day, also of earlier
/// weeks, because a request always holds all of them).
class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.state,
    required this.days,
    required this.catalog,
  });
  final OutputState state;
  final List<WorkDay> days;
  final OutputCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final muted = t.bodyMedium?.copyWith(color: Brand.muted);
    final monday = mondayOf(state.today.date);
    final week = days
        .where(
          (d) =>
              !d.date.isBefore(monday) && d.date.difference(monday).inDays < 7,
        )
        .toList();
    final pieces = week.fold(0, (sum, d) => sum + d.totalPieces);

    final ready = state.requestableDays;
    final amount = formatPeso(totalOfDays(ready, catalog));
    final open = state.openRequest;
    final asked = open == null ? 0.0 : state.totalOf(open, catalog);
    final available = ready.isEmpty
        ? l10n.nothingAvailable
        : !state.hasOutputToRequest
        ? l10n.noOutputToRequest
        : open != null
        ? l10n.availableAfterPayment(amount)
        : ready.any((d) => d.date.isBefore(monday))
        ? l10n.availableWithEarlier(amount)
        : l10n.availableToRequest(amount);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Brand.softBlue,
        border: Border.all(color: Brand.softBlueLine),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                l10n.thisWeek(formatWeek(context, monday)),
                style: t.titleMedium?.copyWith(
                  color: Brand.navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(l10n.piecesCount(pieces), style: muted),
            ],
          ),
          const SizedBox(height: 14),
          Text(l10n.unpaidLabel, style: muted),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatPeso(totalOfDays(week, catalog)),
              style: const TextStyle(
                color: Brand.navy,
                fontSize: 33,
                height: 1.15,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          // A sent request always shows here, not only on the days.
          if (open != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.schedule,
                  size: 18,
                  color: context.statusColors.pendingFg,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    asked > 0
                        ? l10n.requestWaiting(formatPeso(asked))
                        : l10n.requestWaitingNoAmount,
                    style: muted?.copyWith(
                      color: context.statusColors.pendingFg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          if (open != null && state.hasOutputToRequest)
            const SizedBox(height: 4),
          if (open == null || state.hasOutputToRequest)
            Text(available, style: muted),
        ],
      ),
    );
  }
}
