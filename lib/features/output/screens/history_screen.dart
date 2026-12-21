import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/output_models.dart';
import '../output_controller.dart';
import '../widgets/day_widgets.dart';
import '../widgets/output_widgets.dart';

/// History (Ken, 2026-12-19): only what Dina has paid, newest first – the
/// 10 newest payments here, "See all" for the rest. Each payment opens its
/// days, total, method and Dina's note. Asking to be paid is the round
/// button on Your Output.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key, required this.navigationBar});
  final Widget navigationBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(outputControllerProvider);
    final catalog = ref.watch(outputCatalogProvider);
    final paidRequests = s.requests.where((r) => r.isPaid).toList();

    return ScreenFrame(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        leading: const Padding(
          padding: EdgeInsets.all(8),
          child: AppLogo(height: 32),
        ),
      ),
      bottomNavigationBar: navigationBar,
      // Not real time (Ken): pull down to get the latest.
      onRefresh: ref.read(outputControllerProvider.notifier).refresh,
      title: l10n.navHistory,
      subtitle: l10n.historySubtitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoadProblem(
            show: s.loadError,
            onRetry: ref.read(outputControllerProvider.notifier).refresh,
          ),
          if (paidRequests.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  l10n.noPaymentsYet,
                  textAlign: TextAlign.center,
                  style: t.bodyMedium?.copyWith(color: Brand.muted),
                ),
              ),
            )
          else ...[
            for (final (i, r) in paidRequests.take(_shownPaid).indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              _PaidCard(request: r, catalog: catalog),
            ],
            if (paidRequests.length > _shownPaid) ...[
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _PaidHistoryPage(catalog: catalog),
                  ),
                ),
                child: Text(l10n.seeAllPaid(paidRequests.length)),
              ),
            ],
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

/// How many payments History lists before "See all" (Ken: 10).
const _shownPaid = 10;

/// Every payment, newest first (opened from "See all").
class _PaidHistoryPage extends ConsumerWidget {
  const _PaidHistoryPage({required this.catalog});
  final OutputCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final paid = ref
        .watch(outputControllerProvider)
        .requests
        .where((r) => r.isPaid)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.paidHistory)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: paid.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) =>
                  _PaidCard(request: paid[i], catalog: catalog),
            ),
          ),
        ),
      ),
    );
  }
}

String _methodText(AppLocalizations l10n, PayMethod? m) =>
    m == PayMethod.gcash ? l10n.paymentGcash : l10n.paymentCash;

/// One payment in Paid history.
class _PaidCard extends ConsumerWidget {
  const _PaidCard({required this.request, required this.catalog});
  final PaymentRequest request;
  final OutputCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final total = ref.watch(outputControllerProvider).totalOf(request, catalog);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showRequest(context, request, catalog),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.paidOn(formatDay(context, request.paidAt!)),
                      style: t.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_methodText(l10n, request.method)} · '
                      '${l10n.dayCount(request.dates.length)}',
                      style: t.bodySmall?.copyWith(color: Brand.muted),
                    ),
                  ],
                ),
              ),
              Text(
                formatPeso(total),
                style: t.titleSmall?.copyWith(
                  color: context.statusColors.okFg,
                  fontWeight: FontWeight.w800,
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

Future<void> _showRequest(
  BuildContext context,
  PaymentRequest request,
  OutputCatalog catalog,
) => showDialog<void>(
  context: context,
  builder: (_) => _RequestDialog(request: request, catalog: catalog),
);

/// A request's full details: its days (tap one for its table), the total,
/// and – once paid – what Dina gave, how, and her note.
class _RequestDialog extends ConsumerWidget {
  const _RequestDialog({required this.request, required this.catalog});
  final PaymentRequest request;
  final OutputCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(outputControllerProvider);
    // Show the live version (Dina may have corrected or paid it).
    final r = s.requests.firstWhere(
      (x) => x.id == request.id,
      orElse: () => request,
    );
    final days = s.daysOf(r);
    final total = s.totalOf(r, catalog);
    final muted = t.bodySmall?.copyWith(color: Brand.muted);
    final bold = t.titleSmall?.copyWith(fontWeight: FontWeight.w800);

    Widget row(String label, String value, {TextStyle? style}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style ?? t.bodyMedium)),
          Text(value, style: style ?? t.bodyMedium),
        ],
      ),
    );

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
                  r.isPaid
                      ? l10n.paidOn(formatDay(context, r.paidAt!))
                      : l10n.openRequestTitle,
                  style: t.titleLarge?.copyWith(
                    color: Brand.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.submittedOn(
                  '${formatDay(context, r.requestedAt)} '
                  '${formatTime(context, r.requestedAt)}',
                ),
                style: muted,
              ),
              const SizedBox(height: 12),
              Flexible(
                child: Scrollbar(
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(right: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeading(l10n.daysIncluded),
                        for (final d in days)
                          InkWell(
                            onTap: () => showDayDetails(
                              context,
                              day: d,
                              catalog: catalog,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          formatDay(context, d.date),
                                          style: t.bodyMedium,
                                        ),
                                        const SizedBox(height: 2),
                                        DayStatusBadge(d.status),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    formatPeso(
                                      Earnings.of(d.entries, catalog).total,
                                    ),
                                    style: t.bodyMedium,
                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: Brand.muted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const Divider(),
                        row(
                          l10n.requestTotal,
                          formatPeso(total),
                          style: r.isPaid
                              ? bold?.copyWith(color: context.statusColors.okFg)
                              : bold,
                        ),
                        if (r.isPaid) ...[
                          row(
                            l10n.paymentMethodLabel,
                            _methodText(l10n, r.method),
                          ),
                          if (r.note != null && r.note!.isNotEmpty)
                            row(l10n.noteLabel, r.note!),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                autofocus: true,
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.closeLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
