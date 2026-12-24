import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/connection/connection.dart';
import '../../../core/format/ph_mobile.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/blinking_dot.dart';
import '../../../core/widgets/brand_bar.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/popups.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/auth_controller.dart';
import '../../auth/data/models.dart';
import '../../output/data/output_models.dart';
import '../../output/widgets/day_widgets.dart';
import '../../output/widgets/output_widgets.dart';
import '../admin_controller.dart';
import '../data/admin_models.dart';
import '../widgets/admin_widgets.dart';
import 'request_review_screen.dart';

const _jobRoles = ['All Around', 'Sewer', 'Trimmer/Folder'];

String todayText(AppLocalizations l10n, TodayStatus s) => switch (s) {
  TodayStatus.notTimedIn => l10n.todayNotIn,
  TodayStatus.recording => l10n.todayRecording,
  TodayStatus.timedOut => l10n.todayTimedOut,
};

/// Employees (GPT's redesign, 2026-12-23): search by name, All | Inside |
/// Outside and the job role menu work together. Each card shows today's
/// status, the amount not yet paid and whether a request is waiting. The
/// filters stay when coming back from an employee.
class EmployeesScreen extends ConsumerStatefulWidget {
  const EmployeesScreen({
    super.key,
    required this.profile,
    required this.navigationBar,
    required this.profileButton,
  });
  final Profile profile;
  final Widget navigationBar;
  final Widget profileButton;

  @override
  ConsumerState<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends ConsumerState<EmployeesScreen> {
  WorkerKind? _kind;
  String? _role;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    setState(() {
      _kind = null;
      _role = null;
      _search.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(adminControllerProvider);
    final catalog = ref.watch(adminCatalogProvider);
    final q = _search.text.trim().toLowerCase();
    final list = s.employees
        .where(
          (e) =>
              (_kind == null || e.kind == _kind) &&
              (_role == null || e.jobRole == _role) &&
              e.name.toLowerCase().contains(q),
        )
        .toList();

    double unpaid(AdminEmployee e) =>
        (s.openRequestOf(e.id)?.total(catalog) ?? 0) +
        totalOfDays(e.unrequestedDays, catalog);

    return ScreenFrame(
      redesigned: true,
      appBar: BrandBar(action: widget.profileButton),
      bottomNavigationBar: widget.navigationBar,
      title: l10n.navEmployees,
      subtitle: l10n.employeesSubtitle,
      body: Theme(
        data: redesignTheme(Theme.of(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LoadProblem(
              show: s.loadError,
              onRetry: ref.read(adminControllerProvider.notifier).retry,
            ),
            Semantics(
              label: l10n.searchName,
              child: TextField(
                controller: _search,
                maxLength: FieldLimits.search,
                buildCounter: nearLimitCounter,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  hintText: l10n.searchName,
                  prefixIcon: const Icon(Icons.search, color: Brand.muted),
                ),
              ),
            ),
            const SizedBox(height: 10),
            ChoiceSwitch<WorkerKind?>(
              options: [
                (null, l10n.filterAll),
                (WorkerKind.inside, l10n.workerInside),
                (WorkerKind.outside, l10n.workerOutside),
              ],
              value: _kind,
              onChanged: (k) => setState(() => _kind = k),
            ),
            FieldLabel(l10n.jobRoleLabel),
            Align(
              alignment: Alignment.centerLeft,
              child: SortMenu<String>(
                all: l10n.allJobRoles,
                options: [for (final r in _jobRoles) (r, r)],
                value: _role,
                onSelected: (r) => setState(() => _role = r),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        s.hasData ? l10n.anWorkersCount(list.length) : '',
                        style: t.bodyMedium?.copyWith(color: Brand.muted),
                      ),
                    ),
                  ),
                  if (_kind != null || _role != null || q.isNotEmpty)
                    TextButton(
                      onPressed: _clear,
                      child: Text(l10n.clearFilters),
                    ),
                ],
              ),
            ),
            if (!s.hasData) ...[
              if (s.firstLoad)
                const Skeleton(heights: [132, 132, 132], radius: 15, gap: 10),
            ] else if (list.isEmpty)
              EmptyCard(l10n.noEmployeesMatch)
            else
              for (final (i, e) in list.indexed) ...[
                if (i > 0) const SizedBox(height: 10),
                _EmployeeCard(
                  employee: e,
                  requestWaiting: s.openRequestOf(e.id) != null,
                  unpaid: unpaid(e),
                  onTap: () => openFullPage<void>(
                    context,
                    EmployeeDetailScreen(
                      employeeId: e.id,
                      profile: widget.profile,
                    ),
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

class _EmployeeCard extends StatelessWidget {
  const _EmployeeCard({
    required this.employee,
    required this.requestWaiting,
    required this.unpaid,
    required this.onTap,
  });
  final AdminEmployee employee;
  final bool requestWaiting;
  final double unpaid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final e = employee;
    final muted = t.bodyMedium?.copyWith(color: Brand.muted);
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: Brand.line),
      ),
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 14, 10, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.name,
                        style: t.titleMedium?.copyWith(
                          color: Brand.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${kindText(l10n, e.kind)} · ${e.jobRole}',
                        style: muted,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          StatusBadge(
                            todayText(l10n, e.today),
                            // Red = recording now, like everywhere.
                            blinking: e.today == TodayStatus.recording,
                            kind: e.today == TodayStatus.recording
                                ? BadgeKind.error
                                : BadgeKind.info,
                          ),
                          if (requestWaiting)
                            StatusBadge(
                              l10n.requestWaitingBadge,
                              kind: BadgeKind.pending,
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text.rich(
                        TextSpan(
                          text: '${l10n.unpaidLabel} ',
                          children: [
                            TextSpan(
                              text: formatPeso(unpaid),
                              style: const TextStyle(
                                color: Brand.navy,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        style: muted,
                      ),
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

/// One employee: read-only profile (the Super Admin edits accounts), the
/// request waiting for payment, days not yet requested, and paid history.
class EmployeeDetailScreen extends ConsumerWidget {
  const EmployeeDetailScreen({
    super.key,
    required this.employeeId,
    required this.profile,
  });
  final String employeeId;
  final Profile profile;

  Future<void> _allowTimeIn(
    BuildContext context,
    WidgetRef ref,
    AdminEmployee e,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(
      context,
      title: l10n.allowAgainTitle,
      body: l10n.allowAgainBody(e.name),
      confirmLabel: l10n.allowAgainConfirm,
      danger: false,
    );
    if (!ok || !context.mounted) return;
    final done = await ref
        .read(adminControllerProvider.notifier)
        .allowTimeInAgain(e.id);
    if (!done || !context.mounted) return;
    ref
        .read(toastProvider.notifier)
        .show((l10n) => l10n.timeInAgainAllowed(e.name));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(adminControllerProvider);
    final catalog = ref.watch(adminCatalogProvider);
    final e = s.employee(employeeId);
    final open = s.openRequestOf(e.id);
    final paid = s.recentlyPaidOf(e.id, ref.watch(clockProvider)());
    final muted = t.bodyMedium?.copyWith(color: Brand.muted);

    return ScreenFrame(
      redesigned: true,
      appBar: BackBar(l10n.navEmployees),
      title: e.name,
      subtitle: '${kindText(l10n, e.kind)} · ${e.jobRole}',
      body: Theme(
        data: redesignTheme(Theme.of(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProfileCard(employee: e),
            // TESTING ONLY (Ken, 2026-12-19) – remove after testing: lets the
            // employee time in once more today (a new session).
            if (e.allowTimeInAgain || e.today == TodayStatus.timedOut) ...[
              const SizedBox(height: 12),
              if (e.allowTimeInAgain)
                Semantics(
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: Brand.softBlue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      l10n.timeInAgainWaiting,
                      style: t.bodyMedium?.copyWith(
                        color: const Color(0xFF275278),
                      ),
                    ),
                  ),
                )
              else
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                  ),
                  onPressed: () => _allowTimeIn(context, ref, e),
                  child: Text(l10n.allowTimeInAgain),
                ),
              const SizedBox(height: 6),
              Text(l10n.testingOnly, style: muted),
            ],
            const SizedBox(height: 24),
            SectionHeading(l10n.openRequestTitleAdmin),
            const SizedBox(height: 9),
            if (open == null)
              Text(l10n.noOpenRequest, style: muted)
            else
              AdminRequestCard(
                request: open,
                showName: false,
                onTap: () => openRequest(context, open.id, profile),
              ),
            const SizedBox(height: 24),
            SectionHeading(l10n.unrequestedDays),
            const SizedBox(height: 9),
            if (e.unrequestedDays.isEmpty)
              Text(l10n.noUnrequestedDays, style: muted)
            else
              DayList(
                days: e.unrequestedDays,
                catalog: catalog,
                emptyText: l10n.noUnrequestedDays,
                forAdmin: true,
              ),
            const SizedBox(height: 24),
            SectionHeading(l10n.paidHistory),
            const SizedBox(height: 4),
            if (paid.isEmpty)
              Text(l10n.noRecentPayments(paidHistoryDays), style: muted)
            else ...[
              Text(l10n.paidHistoryNote(paidHistoryDays), style: muted),
              const SizedBox(height: 9),
              _PaidList(paid: paid, profile: profile),
            ],
          ],
        ),
      ),
    );
  }
}

/// The newest payments, then See all (Ken, 2026-12-24: the page was too long).
class _PaidList extends StatefulWidget {
  const _PaidList({required this.paid, required this.profile});
  final List<AdminRequest> paid;
  final Profile profile;

  @override
  State<_PaidList> createState() => _PaidListState();
}

class _PaidListState extends State<_PaidList> {
  static const _first = 3;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final paid = widget.paid;
    final shown = _all ? paid : paid.take(_first);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, r) in shown.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          AdminRequestCard(
            request: r,
            showName: false,
            onTap: () => openRequest(context, r.id, widget.profile),
          ),
        ],
        if (paid.length > _first) ...[
          const SizedBox(height: 10),
          OutlinedButton(
            style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
            onPressed: () => setState(() => _all = !_all),
            child: Text(_all ? l10n.showFewer : l10n.seeAllPaid(paid.length)),
          ),
        ],
      ],
    );
  }
}

/// The employee's details, read-only: the Super Admin edits accounts.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.employee});
  final AdminEmployee employee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final e = employee;
    final muted = t.bodyMedium?.copyWith(color: Brand.muted);
    String number(String? n) => n == null ? l10n.notSet : PhMobile.show(n);
    final facts = [
      (l10n.workLocation, kindText(l10n, e.kind)),
      (l10n.jobRoleLabel, e.jobRole),
      (l10n.mobileLabel, number(e.mobile)),
      (
        l10n.addressLabel,
        (e.address?.trim().isEmpty ?? true) ? l10n.notSet : e.address!,
      ),
      (l10n.paymentMethodLabel, methodText(l10n, e.method)),
      if (e.method == PayMethod.gcash) (l10n.gcashLabel, number(e.gcashNo)),
      (l10n.todayLabel, todayText(l10n, e.today)),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 11),
      decoration: BoxDecoration(
        color: Brand.softBlue,
        border: Border.all(color: Brand.softBlueLine),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeading(l10n.employeeProfile),
          const SizedBox(height: 3),
          Text(l10n.profileReadOnly, style: muted),
          const SizedBox(height: 5),
          for (final (label, value) in facts)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: muted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (label == l10n.todayLabel &&
                            e.today == TodayStatus.recording) ...[
                          const BlinkingDot(color: Brand.error),
                          const SizedBox(width: 7),
                        ],
                        Flexible(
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
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
