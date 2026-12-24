import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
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

/// Requests (GPT's redesign, 2026-12-23): Awaiting | Paid with counts, and a
/// search by name. Awaiting = oldest first; Paid = the last 10 days, newest
/// first (Ken; [paidHistoryDays]), 10 rows and then See all. The chosen list and the search stay when coming back from
/// a request; after paying one, the Paid list shows.
class RequestsScreen extends ConsumerStatefulWidget {
  const RequestsScreen({
    super.key,
    required this.profile,
    required this.navigationBar,
    required this.profileButton,
  });
  final Profile profile;
  final Widget navigationBar;
  final Widget profileButton;

  @override
  ConsumerState<RequestsScreen> createState() => _RequestsScreenState();
}

const _shownPaid = 10;

class _RequestsScreenState extends ConsumerState<RequestsScreen> {
  bool _paid = false;
  bool _allPaid = false;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(AdminState s, AdminRequest r) => s
      .employee(r.employeeId)
      .name
      .toLowerCase()
      .contains(_search.text.trim().toLowerCase());

  Future<void> _open(AdminRequest r) async {
    final justPaid = await openRequest(context, r.id, widget.profile);
    if (justPaid && mounted) setState(() => _paid = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(adminControllerProvider);
    final paid = s.recentlyPaid(ref.watch(clockProvider)());
    final all = _paid ? paid : s.awaiting;
    final list = all.where((r) => _matches(s, r)).toList();
    final shown = _paid && !_allPaid ? list.take(_shownPaid).toList() : list;

    return ScreenFrame(
      redesigned: true,
      appBar: BrandBar(action: widget.profileButton),
      bottomNavigationBar: widget.navigationBar,
      title: l10n.requestsTitle,
      subtitle: _paid
          ? l10n.requestsPaidSubtitle(paidHistoryDays)
          : l10n.requestsSubtitle,
      body: Theme(
        data: redesignTheme(Theme.of(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LoadProblem(
              show: s.loadError,
              onRetry: ref.read(adminControllerProvider.notifier).retry,
            ),
            ChoiceSwitch<bool>(
              options: [
                (
                  false,
                  s.hasData
                      ? '${l10n.filterAwaiting} (${s.awaiting.length})'
                      : l10n.filterAwaiting,
                ),
                (
                  true,
                  s.hasData
                      ? '${l10n.statusPaid} (${paid.length})'
                      : l10n.statusPaid,
                ),
              ],
              value: _paid,
              onChanged: (v) => setState(() => _paid = v),
            ),
            const SizedBox(height: 10),
            Semantics(
              label: l10n.searchEmployee,
              child: TextField(
                controller: _search,
                maxLength: FieldLimits.search,
                buildCounter: nearLimitCounter,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  hintText: l10n.searchEmployee,
                  prefixIcon: const Icon(Icons.search, color: Brand.muted),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (!s.hasData) ...[
              if (s.firstLoad)
                const Skeleton(heights: [128, 128, 128], radius: 15, gap: 10),
            ] else if (shown.isEmpty)
              EmptyCard(
                all.isEmpty
                    ? (_paid
                          ? l10n.noRecentPayments(paidHistoryDays)
                          : l10n.noRequestsWaiting)
                    : l10n.pickerNoMatch,
              )
            else
              for (final (i, r) in shown.indexed) ...[
                if (i > 0) const SizedBox(height: 10),
                AdminRequestCard(request: r, onTap: () => _open(r)),
              ],
            if (shown.length < list.length) ...[
              const SizedBox(height: 10),
              OutlinedButton(
                style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
                onPressed: () => setState(() => _allPaid = true),
                child: Text(l10n.seeAllPaid(list.length)),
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
