import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/data/models.dart';
import '../../output/widgets/output_widgets.dart';
import '../admin_controller.dart';
import '../data/admin_models.dart';

/// Dina's Home (GPT's Admin draft): overview first – requests waiting and
/// the priced amount to prepare, today's workers (inside and outside both
/// time in), and warnings.
/// The figures are a first pick; Ken has not chosen the final Home metrics.
class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({
    super.key,
    required this.profile,
    required this.navigationBar,
    required this.onOpenRequests,
  });
  final Profile profile;
  final Widget navigationBar;
  final VoidCallback onOpenRequests;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(adminControllerProvider);
    final catalog = ref.watch(adminCatalogProvider);
    final waiting = s.awaiting;
    final priced = waiting.fold(0.0, (sum, r) => sum + r.total(catalog));
    int count(TodayStatus st) => s.employees.where((e) => e.today == st).length;
    final pendingRequests = waiting
        .where((r) => r.pendingLines(catalog) > 0)
        .length;
    final zeroDays = [
      for (final r in waiting)
        for (final d in r.days)
          if (d.entries.isEmpty && d.zeroReason != null) d,
    ].length;

    Widget figure(String value, String label) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: t.headlineSmall?.copyWith(
              color: Brand.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: t.bodySmall?.copyWith(color: Brand.muted),
          ),
        ],
      ),
    );

    return ScreenFrame(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        leading: const Padding(
          padding: EdgeInsets.all(8),
          child: AppLogo(height: 32),
        ),
      ),
      bottomNavigationBar: navigationBar,
      header: Text(
        l10n.homeHello(profile.fullName),
        style: t.bodyLarge?.copyWith(color: Brand.muted),
      ),
      title: l10n.navHome,
      subtitle: l10n.adminHomeSubtitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoadProblem(
            show: s.loadError,
            onRetry: ref.read(adminControllerProvider.notifier).refresh,
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onOpenRequests,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.requestsWaiting,
                            style: t.bodySmall?.copyWith(color: Brand.muted),
                          ),
                          Text(
                            '${waiting.length}',
                            style: t.headlineMedium?.copyWith(
                              color: Brand.navy,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            l10n.pricedSoFar(formatPeso(priced)),
                            style: t.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Brand.muted),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionHeading(l10n.todayAll),
          const SizedBox(height: 6),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      figure(
                        '${count(TodayStatus.recording)}',
                        l10n.todayRecording,
                      ),
                      figure(
                        '${count(TodayStatus.timedOut)}',
                        l10n.todayTimedOut,
                      ),
                      figure(
                        '${count(TodayStatus.notTimedIn)}',
                        l10n.todayNotIn,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionHeading(l10n.warningsTitle),
          const SizedBox(height: 6),
          if (pendingRequests == 0 && zeroDays == 0)
            NoticeBox(l10n.noWarnings, kind: BadgeKind.ok)
          else ...[
            if (pendingRequests > 0)
              NoticeBox(
                l10n.ratePendingWarning(pendingRequests),
                kind: BadgeKind.pending,
              ),
            if (pendingRequests > 0 && zeroDays > 0) const SizedBox(height: 8),
            if (zeroDays > 0) NoticeBox(l10n.zeroDaysWarning(zeroDays)),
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
