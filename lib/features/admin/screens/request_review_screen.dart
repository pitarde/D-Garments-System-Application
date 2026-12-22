import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/data/models.dart';
import '../../output/data/output_models.dart';
import '../../output/widgets/output_widgets.dart';
import '../admin_controller.dart';
import '../widgets/admin_widgets.dart';

/// Opens one request's review page (back arrow returns to the same list).
Future<void> openRequest(BuildContext context, String id, Profile me) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RequestReviewScreen(requestId: id, profile: me),
      ),
    );

/// Request review (GPT's Admin draft): who, how they are paid, who is
/// reviewing, the full priced total and the days. Opening a waiting request
/// makes Dina its reviewer (another admin then can't change or pay it).
/// "Mark as paid" is pinned at the bottom and stays off – with the reason
/// shown – while a line has no price or another admin is reviewing.
class RequestReviewScreen extends ConsumerStatefulWidget {
  const RequestReviewScreen({
    super.key,
    required this.requestId,
    required this.profile,
  });
  final String requestId;
  final Profile profile;

  @override
  ConsumerState<RequestReviewScreen> createState() =>
      _RequestReviewScreenState();
}

class _RequestReviewScreenState extends ConsumerState<RequestReviewScreen> {
  String get _me => widget.profile.fullName;

  @override
  void initState() {
    super.initState();
    // Claim after the first frame (providers can't change during build).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(adminControllerProvider.notifier).claim(widget.requestId, _me);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(adminControllerProvider);
    final c = ref.read(adminControllerProvider.notifier);
    final catalog = ref.watch(adminCatalogProvider);
    final r = s.request(widget.requestId);
    final emp = s.employee(r.employeeId);
    final pending = r.pendingLines(catalog);
    final mine = c.canEdit(r, _me);
    final muted = t.bodySmall?.copyWith(color: Brand.muted);

    Widget row(String label, String value, {TextStyle? style}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: t.bodyMedium)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style:
                  style ?? t.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    return ScreenFrame(
      appBar: AppBar(title: Text(l10n.requestsTitle)),
      title: emp.name,
      subtitle:
          '${kindText(l10n, emp.kind)} · ${emp.jobRole} · '
          '${l10n.submittedOn(formatDay(context, r.requestedAt))}',
      primary: r.isPaid
          ? null
          : MainButton(
              label: l10n.markAsPaid,
              busy: s.paying,
              onPressed: c.canPay(r, _me)
                  ? () => showMarkPaid(context, ref, requestId: r.id, me: _me)
                  : null,
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  row(
                    l10n.paymentMethodLabel,
                    methodText(l10n, r.isPaid ? r.method : emp.method),
                  ),
                  if ((r.isPaid ? r.method : emp.method) == PayMethod.gcash)
                    row(l10n.gcashLabel, emp.gcashNo ?? l10n.notSet),
                  row(l10n.reviewerLabel, r.reviewer ?? l10n.nobodyYet),
                  const Divider(),
                  row(
                    l10n.requestTotalLabel,
                    formatPeso(
                      r.isPaid ? (r.paidAmount ?? 0) : r.total(catalog),
                    ),
                    style: t.titleLarge?.copyWith(
                      color: r.isPaid ? context.statusColors.okFg : Brand.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (r.isPaid)
                    Text(
                      l10n.paidLine(
                        formatPeso(r.paidAmount ?? 0),
                        formatDay(context, r.paidAt!),
                      ),
                      style: muted,
                    ),
                  if (r.adjustedBy != null) ...[
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: StatusBadge(
                        l10n.adjustedBy(r.adjustedBy!),
                        kind: BadgeKind.info,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.adjustedNote(
                        formatDay(context, r.adjustedAt!),
                        formatPeso(r.previousAmount ?? 0),
                      ),
                      style: muted,
                    ),
                  ],
                  if (r.isPaid && r.note != null) ...[
                    const SizedBox(height: 4),
                    Text('${l10n.noteLabel}: ${r.note}', style: muted),
                  ],
                ],
              ),
            ),
          ),
          if (!mine) ...[
            const SizedBox(height: 12),
            NoticeBox(
              l10n.otherReviewing(r.reviewer!),
              kind: BadgeKind.pending,
            ),
          ],
          if (pending > 0 && !r.isPaid) ...[
            const SizedBox(height: 12),
            NoticeBox(l10n.ratePendingBlock(pending), kind: BadgeKind.pending),
          ],
          const SizedBox(height: 16),
          SectionHeading(l10n.daysInRequest),
          const SizedBox(height: 6),
          for (final (i, d) in r.days.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            _ReviewDayCard(
              day: d,
              catalog: catalog,
              onTap: () =>
                  showAdminDay(context, requestId: r.id, dayIndex: i, me: _me),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewDayCard extends StatelessWidget {
  const _ReviewDayCard({
    required this.day,
    required this.catalog,
    required this.onTap,
  });
  final WorkDay day;
  final OutputCatalog catalog;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final earnings = Earnings.of(day.entries, catalog);
    final changed =
        day.removed.isNotEmpty ||
        day.entries.any((e) => reviewNotes(l10n, e).isNotEmpty);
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
                            formatDay(context, day.date),
                            style: t.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          formatPeso(earnings.total),
                          style: t.titleSmall?.copyWith(
                            color: Brand.navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${dayTimes(context, l10n, day)} · '
                      '${l10n.piecesCount(earnings.pieces)}',
                      style: t.bodySmall?.copyWith(color: Brand.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      day.entries.isEmpty && day.zeroReason != null
                          ? l10n.zeroDayNote(
                              zeroReasonText(l10n, day.zeroReason!),
                            )
                          : earnings.hasPending
                          ? l10n.ratePendingNote
                          : l10n.tapToCheck,
                      style: t.bodySmall?.copyWith(
                        color: earnings.hasPending
                            ? context.statusColors.pendingFg
                            : null,
                      ),
                    ),
                    if (changed || day.savedOffline || day.autoTimedOut) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (changed)
                            StatusBadge(
                              l10n.changedBadge,
                              kind: BadgeKind.info,
                            ),
                          if (day.savedOffline)
                            StatusBadge(
                              l10n.savedOffline,
                              kind: BadgeKind.pending,
                            ),
                          if (day.autoTimedOut) const AutoTimeOutBadge(),
                        ],
                      ),
                    ],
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
