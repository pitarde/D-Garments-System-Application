import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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

/// History (GPT's redesign, 2026-12-23): only what Dina has paid, newest
/// first, for the last 10 days (Ken; [paidHistoryDays]). A payment opens its
/// summary; a day in it opens inside the same pop-up.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key, required this.navigationBar});
  final Widget navigationBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(outputControllerProvider);
    final paid = s.recentlyPaid;
    final refresh = ref.read(outputControllerProvider.notifier).refresh;

    return ScreenFrame(
      redesigned: true,
      appBar: BrandBar(
        action: NoticesButton(count: s.unreadNotices, round: true),
      ),
      bottomNavigationBar: navigationBar,
      // Not real time (Ken): pull down to get the latest.
      onRefresh: refresh,
      title: l10n.navHistory,
      subtitle: l10n.historySubtitle(paidHistoryDays),
      body: Theme(
        data: redesignTheme(Theme.of(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LoadProblem(
              show: s.loadError || (!s.hasData && !s.loading),
              onRetry: refresh,
            ),
            if (!s.hasData) ...[
              // Not read yet: never "no payments".
              if (s.firstLoad) const Skeleton(heights: [68, 68, 68]),
            ] else if (paid.isEmpty)
              EmptyCard(l10n.noRecentPayments(paidHistoryDays))
            else
              for (final (i, r) in paid.indexed) ...[
                if (i > 0) const SizedBox(height: 8),
                _PaidRow(
                  title: l10n.paidOn(formatDay(context, r.paidAt!)),
                  detail: Text(
                    '${_methodText(l10n, r.method)} · '
                    '${l10n.dayCount(r.dates.length)}',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: Brand.muted),
                  ),
                  amount: s.totalOf(r, s.catalog),
                  onTap: () => showRedesignPopup<void>(
                    context,
                    dismissible: true,
                    fadeOnly: true,
                    list: true,
                    child: _PaymentPopup(request: r),
                  ),
                ),
              ],
            if (s.isSample) ...[
              const SizedBox(height: 20),
              NoticeBox(l10n.sampleDataNote, icon: Icons.science_outlined),
            ],
          ],
        ),
      ),
    );
  }
}

String _methodText(AppLocalizations l10n, PayMethod? m) =>
    m == PayMethod.gcash ? l10n.paymentGcash : l10n.paymentCash;

/// A payment in the list, or ([tinted]) a day inside a payment: title,
/// a line under it, the green amount and a chevron.
class _PaidRow extends StatelessWidget {
  const _PaidRow({
    required this.title,
    required this.detail,
    required this.amount,
    required this.onTap,
    this.tinted = false,
    this.autofocus = false,
  });
  final String title;
  final Widget detail;
  final double amount;
  final VoidCallback onTap;
  final bool tinted, autofocus;

  @override
  Widget build(BuildContext context) {
    final strong = Theme.of(context).textTheme.titleSmall?.copyWith(
      color: Brand.navy,
      fontSize: 16,
      fontWeight: FontWeight.w800,
    );
    return Material(
      color: tinted ? Brand.mint : Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: tinted ? Brand.mintLine : Brand.line),
      ),
      child: InkWell(
        autofocus: autofocus,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: strong),
                    const SizedBox(height: 5),
                    detail,
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatPeso(amount),
                style: strong?.copyWith(color: context.statusColors.okFg),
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

/// One payment: when it was sent, its days, the total, how it was paid and
/// Dina's note. A day slides in inside the same pop-up.
class _PaymentPopup extends ConsumerStatefulWidget {
  const _PaymentPopup({required this.request});
  final PaymentRequest request;

  @override
  ConsumerState<_PaymentPopup> createState() => _PaymentPopupState();
}

class _PaymentPopupState extends ConsumerState<_PaymentPopup> {
  /// Where the summary was scrolled to when a day was opened.
  double _offset = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(outputControllerProvider);
    // Show the live version (Dina may have corrected it).
    final r = s.requests.firstWhere(
      (x) => x.id == widget.request.id,
      orElse: () => widget.request,
    );
    return DayDrillPopup(
      title: l10n.paidOn(formatDay(context, r.paidAt!)),
      catalog: s.catalog,
      summary: (context, openDay, last) =>
          _summary(context, s, r, openDay, last),
    );
  }

  Widget _summary(
    BuildContext context,
    OutputState s,
    PaymentRequest r,
    ValueChanged<WorkDay> openDay,
    WorkDay? last,
  ) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;

    Widget row(
      String label,
      String value, {
      TextStyle? style,
      Color? valueColor,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: style ?? t.bodyMedium),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: (style ?? t.bodyMedium)?.copyWith(color: valueColor),
            ),
          ),
        ],
      ),
    );

    return KeepOffset(
      initial: _offset,
      onChanged: (v) => _offset = v,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.submittedOn(
              '${formatDay(context, r.requestedAt)} · '
              '${formatTime(context, r.requestedAt)}',
            ),
            style: t.bodyMedium?.copyWith(color: Brand.muted),
          ),
          const SizedBox(height: 16),
          SectionHeading(l10n.daysIncluded),
          const SizedBox(height: 8),
          for (final (i, d) in s.daysOf(r).indexed) ...[
            if (i > 0) const SizedBox(height: 8),
            _PaidRow(
              tinted: true,
              autofocus: last != null && last.id == d.id,
              title: formatDay(context, d.date),
              detail: DayStatusBadge(d.status, short: true),
              amount: Earnings.of(d.entries, s.catalog).total,
              onTap: () => openDay(d),
            ),
          ],
          const SizedBox(height: 14),
          TotalBox(
            child: row(
              l10n.requestTotal,
              formatPeso(s.totalOf(r, s.catalog)),
              // Like the Total of the Time out sheet (Ken, 2026-12-24).
              style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              valueColor: Brand.navy,
            ),
          ),
          const SizedBox(height: 6),
          row(l10n.paymentMethodLabel, _methodText(l10n, r.method)),
          if (r.note != null && r.note!.isNotEmpty)
            row(l10n.noteLabel, r.note!),
        ],
      ),
    );
  }
}
