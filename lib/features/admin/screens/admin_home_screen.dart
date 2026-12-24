import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/blinking_dot.dart';
import '../../../core/widgets/brand_bar.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/data/models.dart';
import '../../output/data/output_models.dart';
import '../../output/widgets/output_widgets.dart';
import '../admin_controller.dart';
import '../data/admin_models.dart';

/// Dina's Home (GPT's redesign, 2026-12-23): what needs her attention –
/// waiting payment requests with the priced amount to prepare, today's
/// workers (inside and outside both time in and out – Ken, 2026-12-19) and
/// the warnings.
class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({
    super.key,
    required this.profile,
    required this.navigationBar,
    required this.profileButton,
    required this.onOpenRequests,
  });
  final Profile profile;
  final Widget navigationBar;
  final Widget profileButton;
  final VoidCallback onOpenRequests;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(adminControllerProvider);
    final catalog = ref.watch(adminCatalogProvider);
    final waiting = s.awaiting;
    final priced = waiting.fold(0.0, (sum, r) => sum + r.total(catalog));
    int count(TodayStatus st) =>
        s.employees.where((e) => e.active && e.today == st).length;
    final warnings = HomeWarnings.of(waiting, catalog);

    return ScreenFrame(
      redesigned: true,
      appBar: BrandBar(action: profileButton),
      bottomNavigationBar: navigationBar,
      header: Text(
        l10n.homeHello(profile.fullName),
        style: const TextStyle(
          color: Brand.muted,
          fontSize: 18,
          fontWeight: FontWeight.w500,
        ),
      ),
      title: l10n.navHome,
      subtitle: l10n.adminHomeSubtitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoadProblem(
            show: s.loadError,
            onRetry: ref.read(adminControllerProvider.notifier).retry,
          ),
          if (s.firstLoad) ...[
            const Skeleton(heights: [118], radius: 16),
            const SizedBox(height: 24),
            SectionHeading(l10n.todayAll),
            const SizedBox(height: 9),
            const Skeleton(heights: [78], radius: 15),
            const SizedBox(height: 24),
            SectionHeading(l10n.warningsTitle),
            const SizedBox(height: 9),
            const Skeleton(heights: [44], radius: 12),
          ],
          if (s.hasData) ...[
            _WaitingCard(
              count: waiting.length,
              priced: priced,
              onTap: onOpenRequests,
            ),
            const SizedBox(height: 24),
            SectionHeading(l10n.todayAll),
            const SizedBox(height: 9),
            _TodayCard(
              figures: [
                (count(TodayStatus.recording), l10n.todayRecording),
                (count(TodayStatus.timedOut), l10n.todayTimedOut),
                (count(TodayStatus.notTimedIn), l10n.todayNotIn),
              ],
            ),
            const SizedBox(height: 24),
            SectionHeading(l10n.warningsTitle),
            const SizedBox(height: 9),
            if (warnings.unpricedRequests > 0)
              _Notice(
                l10n.ratePendingWarning(warnings.unpricedRequests),
                icon: Icons.error_outline,
                background: const Color(0xFFFFF1DF),
                color: const Color(0xFF874400),
              ),
            if (warnings.unpricedRequests > 0 && warnings.zeroDays > 0)
              const SizedBox(height: 8),
            if (warnings.zeroDays > 0)
              _Notice(
                l10n.zeroDaysWarning(warnings.zeroDays),
                icon: Icons.info_outline,
                background: Brand.softBlue,
                color: const Color(0xFF275278),
              ),
            if (warnings.none)
              _Notice(
                l10n.noWarnings,
                icon: Icons.check_circle_outline,
                background: const Color(0xFFE8F5EB),
                color: const Color(0xFF226341),
              ),
          ],
          if (s.isSample) ...[
            const SizedBox(height: 20),
            NoticeBox(l10n.sampleDataNote, icon: Icons.science_outlined),
          ],
        ],
      ),
    );
  }
}

/// What the Warnings count. Only requests waiting to be paid: paid ones and
/// days not requested yet never count.
class HomeWarnings {
  const HomeWarnings({required this.unpricedRequests, required this.zeroDays});

  factory HomeWarnings.of(
    Iterable<AdminRequest> waiting,
    OutputCatalog catalog,
  ) => HomeWarnings(
    unpricedRequests: waiting.where((r) => r.pendingLines(catalog) > 0).length,
    zeroDays: [
      for (final r in waiting)
        for (final d in r.days)
          if (d.entries.isEmpty && (d.zeroReason ?? '').trim().isNotEmpty) d,
    ].length,
  );

  /// Requests with at least one line without a price (each counts once).
  final int unpricedRequests;

  /// Days without output that have a reason.
  final int zeroDays;

  bool get none => unpricedRequests == 0 && zeroDays == 0;
}

/// Payment requests waiting and their priced amount; opens Requests.
class _WaitingCard extends StatelessWidget {
  const _WaitingCard({
    required this.count,
    required this.priced,
    required this.onTap,
  });
  final int count;
  final double priced;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: Brand.muted);
    return Material(
      color: Brand.softBlue,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Brand.softBlueLine),
      ),
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 10, 15),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.requestsWaiting, style: muted),
                      const SizedBox(height: 2),
                      Text(
                        '$count',
                        style: const TextStyle(
                          color: Brand.navy,
                          fontSize: 35,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(l10n.pricedSoFar(formatPeso(priced)), style: muted),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Brand.navy),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Recording | Timed out | Not timed in.
class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.figures});
  final List<(int, String)> figures;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Brand.line),
        borderRadius: BorderRadius.circular(15),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, (value, label)) in figures.indexed) ...[
              if (i > 0) const VerticalDivider(width: 1, color: Brand.line),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: MergeSemantics(
                    child: Column(
                      children: [
                        Text(
                          '$value',
                          style: const TextStyle(
                            color: Brand.navy,
                            fontSize: 26,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // The first figure: someone is recording now.
                            if (i == 0 && value > 0) ...[
                              const BlinkingDot(color: Brand.error),
                              const SizedBox(width: 6),
                            ],
                            Flexible(
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: Brand.muted),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One warning, or the all-clear: text only, nothing happens on a tap.
class _Notice extends StatelessWidget {
  const _Notice(
    this.text, {
    required this.icon,
    required this.background,
    required this.color,
  });
  final String text;
  final IconData icon;
  final Color background, color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}
