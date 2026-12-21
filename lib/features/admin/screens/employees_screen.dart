import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/connection/connection.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/data/models.dart';
import '../../output/data/output_models.dart';
import '../../output/widgets/day_widgets.dart';
import '../../output/widgets/output_widgets.dart';
import '../admin_controller.dart';
import '../data/admin_models.dart';
import '../widgets/admin_widgets.dart';
import 'request_review_screen.dart';

const _jobRoles = ['Sewer', 'Trimmer/Folder', 'All Around'];

String todayText(AppLocalizations l10n, TodayStatus s) => switch (s) {
  TodayStatus.notTimedIn => l10n.todayNotIn,
  TodayStatus.recording => l10n.todayRecording,
  TodayStatus.timedOut => l10n.todayTimedOut,
};

/// Employees (GPT's Admin draft): search, Inside/Outside chips and a job
/// role choice; each card shows today's status, the
/// amount not yet paid and whether a request is waiting.
class EmployeesScreen extends ConsumerStatefulWidget {
  const EmployeesScreen({
    super.key,
    required this.profile,
    required this.navigationBar,
  });
  final Profile profile;
  final Widget navigationBar;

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
        e.unrequestedDays.fold(
          0.0,
          (sum, d) => sum + Earnings.of(d.entries, catalog).total,
        );

    return ScreenFrame(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        leading: const Padding(
          padding: EdgeInsets.all(8),
          child: AppLogo(height: 32),
        ),
      ),
      bottomNavigationBar: widget.navigationBar,
      title: l10n.navEmployees,
      subtitle: l10n.employeesSubtitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoadProblem(
            show: s.loadError,
            onRetry: ref.read(adminControllerProvider.notifier).refresh,
          ),
          TextField(
            controller: _search,
            maxLength: FieldLimits.search,
            buildCounter: nearLimitCounter,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.searchName,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final k in [null, WorkerKind.inside, WorkerKind.outside])
                ChoiceChip(
                  label: Text(
                    k == null
                        ? l10n.filterAll
                        : k == WorkerKind.inside
                        ? l10n.workerInside
                        : l10n.workerOutside,
                  ),
                  selected: _kind == k,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _kind = k),
                ),
            ],
          ),
          const SizedBox(height: 8),
          AppDropdown<int>(
            label: l10n.jobRoleLabel,
            value: _role == null ? 0 : _jobRoles.indexOf(_role!) + 1,
            options: [
              (0, l10n.allJobRoles),
              for (final (i, r) in _jobRoles.indexed) (i + 1, r),
            ],
            onChanged: (i) => setState(
              () => _role = (i == null || i == 0) ? null : _jobRoles[i - 1],
            ),
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  l10n.noEmployeesMatch,
                  textAlign: TextAlign.center,
                  style: t.bodyMedium?.copyWith(color: Brand.muted),
                ),
              ),
            )
          else
            for (final (i, e) in list.indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => EmployeeDetailScreen(
                        employeeId: e.id,
                        profile: widget.profile,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.name,
                                style: t.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${kindText(l10n, e.kind)} · ${e.jobRole}',
                                style: t.bodySmall?.copyWith(
                                  color: Brand.muted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  StatusBadge(
                                    todayText(l10n, e.today),
                                    kind: BadgeKind.info,
                                  ),
                                  if (s.openRequestOf(e.id) != null)
                                    StatusBadge(
                                      l10n.requestWaitingBadge,
                                      kind: BadgeKind.pending,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.unpaidAmount(formatPeso(unpaid(e))),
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(adminControllerProvider);
    final catalog = ref.watch(adminCatalogProvider);
    final e = s.employee(employeeId);
    final open = s.openRequestOf(e.id);
    final paid = s.paidOf(e.id);
    final muted = t.bodyMedium?.copyWith(color: Brand.muted);

    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: t.bodyMedium)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    return ScreenFrame(
      appBar: AppBar(title: Text(l10n.navEmployees)),
      title: e.name,
      subtitle: '${kindText(l10n, e.kind)} · ${e.jobRole}',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.profileReadOnly, style: t.bodySmall),
                  const Divider(),
                  row(l10n.workerTypeLabel, kindText(l10n, e.kind)),
                  row(l10n.jobRoleLabel, e.jobRole),
                  row(l10n.mobileLabel, e.mobile ?? l10n.notSet),
                  row(
                    l10n.addressLabel,
                    (e.address?.trim().isEmpty ?? true)
                        ? l10n.notSet
                        : e.address!,
                  ),
                  row(l10n.paymentMethodLabel, methodText(l10n, e.method)),
                  if (e.method == PayMethod.gcash)
                    row(l10n.gcashLabel, e.gcashNo ?? l10n.notSet),
                  row(l10n.todayLabel, todayText(l10n, e.today)),
                ],
              ),
            ),
          ),
          // TESTING ONLY (Ken, 2026-12-19) – remove after testing: lets the
          // employee time in once more today (a new session).
          const SizedBox(height: 12),
          if (e.allowTimeInAgain)
            NoticeBox(l10n.timeInAgainWaiting, icon: Icons.science_outlined)
          else
            OutlinedButton.icon(
              icon: const Icon(Icons.science_outlined),
              label: Text(l10n.allowTimeInAgain),
              onPressed: () async {
                final ok = await ref
                    .read(adminControllerProvider.notifier)
                    .allowTimeInAgain(e.id);
                if (!context.mounted || !ok) return;
                ref
                    .read(toastProvider.notifier)
                    .show((l10n) => l10n.timeInAgainAllowed(e.name));
              },
            ),
          const SizedBox(height: 4),
          Text(
            l10n.testingOnly,
            style: t.bodySmall?.copyWith(color: Brand.muted),
          ),
          const SizedBox(height: 16),
          SectionHeading(l10n.openRequestTitleAdmin),
          const SizedBox(height: 6),
          if (open == null)
            Text(l10n.noOpenRequest, style: muted)
          else
            AdminRequestCard(
              request: open,
              showName: false,
              onTap: () => openRequest(context, open.id, profile),
            ),
          const SizedBox(height: 16),
          SectionHeading(l10n.unrequestedDays),
          const SizedBox(height: 6),
          if (e.unrequestedDays.isEmpty)
            Text(l10n.noUnrequestedDays, style: muted)
          else
            DayList(
              days: e.unrequestedDays,
              catalog: catalog,
              emptyText: l10n.noUnrequestedDays,
            ),
          const SizedBox(height: 16),
          SectionHeading(l10n.paidHistory),
          const SizedBox(height: 6),
          if (paid.isEmpty)
            Text(l10n.noPaymentsYet, style: muted)
          else
            for (final (i, r) in paid.indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              AdminRequestCard(
                request: r,
                showName: false,
                onTap: () => openRequest(context, r.id, profile),
              ),
            ],
        ],
      ),
    );
  }
}
