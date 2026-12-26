import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../output/data/output_models.dart';
import '../../output/widgets/output_widgets.dart';
import '../admin_controller.dart';
import '../data/admin_models.dart';

String methodText(AppLocalizations l10n, PayMethod? m) =>
    m == PayMethod.gcash ? l10n.paymentGcash : l10n.paymentCash;

String kindText(AppLocalizations l10n, WorkerKind k) =>
    k == WorkerKind.inside ? l10n.workerInside : l10n.workerOutside;

/// Time in/out of a day (inside and outside workers alike).
String dayTimes(BuildContext context, AppLocalizations l10n, WorkDay d) =>
    d.timeIn == null
    ? l10n.notTimedIn
    : d.timeOut == null
    ? l10n.timedInAt(formatTime(context, d.timeIn!))
    : l10n.timeInOut(
        formatTime(context, d.timeIn!),
        formatTime(context, d.timeOut!),
      );

/// One payment request in a list (Requests, Employee detail).
class AdminRequestCard extends ConsumerWidget {
  const AdminRequestCard({
    super.key,
    required this.request,
    required this.onTap,
    this.showName = true,
  });
  final AdminRequest request;
  final VoidCallback onTap;
  final bool showName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(adminControllerProvider);
    final catalog = ref.watch(adminCatalogProvider);
    final r = request;
    final emp = s.employee(r.employeeId);
    final pending = r.pendingLines(catalog);
    final amount = r.isPaid ? (r.paidAmount ?? 0) : r.total(catalog);
    final when = r.isPaid
        ? l10n.paidOn(formatDay(context, r.paidAt!))
        : l10n.submittedOn(formatDay(context, r.requestedAt));

    final muted = t.bodyMedium?.copyWith(color: Brand.muted);
    final badges = [
      if (showName && !emp.active)
        StatusBadge(l10n.deactivatedBadge, kind: BadgeKind.info),
      if (pending > 0 && !r.isPaid)
        StatusBadge(l10n.ratePendingCount(pending), kind: BadgeKind.pending),
      if (r.adjustedBy != null)
        StatusBadge(l10n.adjustedBy(r.adjustedBy!), kind: BadgeKind.info),
    ];

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: Brand.line),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 14, 10, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      showName ? emp.name : when,
                      style: t.titleMedium?.copyWith(
                        color: Brand.navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DayStatusBadge(
                    r.isPaid ? DayStatus.paid : DayStatus.awaiting,
                    short: true,
                  ),
                ],
              ),
              if (showName) ...[
                const SizedBox(height: 4),
                Text(
                  '${kindText(l10n, emp.kind)} · ${emp.jobRole} · $when',
                  style: muted,
                ),
              ],
              const SizedBox(height: 6),
              Text(
                '${l10n.dayCount(r.days.length)} · '
                '${l10n.piecesCount(r.pieces)}',
                style: t.bodySmall?.copyWith(color: Brand.muted),
              ),
              if (badges.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: badges),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      formatPeso(amount),
                      style: t.titleLarge?.copyWith(
                        color: r.isPaid
                            ? context.statusColors.okFg
                            : Brand.navy,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    methodText(l10n, r.isPaid ? r.method : emp.method),
                    style: muted,
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right, color: Brand.navy),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The catalog Dina picks from for [employee]: that job role's operations
/// only (same rule as the employee's own Add output; from the server), and
/// what was switched off after [day] started.
OutputCatalog catalogFor(AdminEmployee employee, WorkDay day) =>
    employee.catalogOn(day);
