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
import '../widgets/admin_widgets.dart';
import 'request_review_screen.dart';

/// Requests (GPT's Admin draft): chips Awaiting · Paid with counts, search
/// by name. Awaiting = oldest first; Paid = newest first, 10 then See all.
/// The chosen chip and search stay when coming back from a request.
class RequestsScreen extends ConsumerStatefulWidget {
  const RequestsScreen({
    super.key,
    required this.profile,
    required this.navigationBar,
  });
  final Profile profile;
  final Widget navigationBar;

  @override
  ConsumerState<RequestsScreen> createState() => _RequestsScreenState();
}

const _shownPaid = 10;

class _RequestsScreenState extends ConsumerState<RequestsScreen> {
  bool _paid = false;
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

  void _open(AdminRequest r) => openRequest(context, r.id, widget.profile);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(adminControllerProvider);
    final all = _paid ? s.paid : s.awaiting;
    final list = all.where((r) => _matches(s, r)).toList();
    final shown = _paid ? list.take(_shownPaid).toList() : list;

    return ScreenFrame(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        leading: const Padding(
          padding: EdgeInsets.all(8),
          child: AppLogo(height: 32),
        ),
      ),
      bottomNavigationBar: widget.navigationBar,
      title: l10n.requestsTitle,
      subtitle: l10n.requestsSubtitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoadProblem(
            show: s.loadError,
            onRetry: ref.read(adminControllerProvider.notifier).refresh,
          ),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: Text('${l10n.filterAwaiting} (${s.awaiting.length})'),
                selected: !_paid,
                showCheckmark: false,
                onSelected: (_) => setState(() => _paid = false),
              ),
              ChoiceChip(
                label: Text('${l10n.statusPaid} (${s.paid.length})'),
                selected: _paid,
                showCheckmark: false,
                onSelected: (_) => setState(() => _paid = true),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _search,
            maxLength: FieldLimits.search,
            buildCounter: nearLimitCounter,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.searchEmployee,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 6),
          if (shown.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  all.isEmpty
                      ? (_paid ? l10n.noPaymentsYet : l10n.noRequestsWaiting)
                      : l10n.pickerNoMatch,
                  textAlign: TextAlign.center,
                  style: t.bodyMedium?.copyWith(color: Brand.muted),
                ),
              ),
            )
          else
            for (final (i, r) in shown.indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              AdminRequestCard(request: r, onTap: () => _open(r)),
            ],
          if (_paid && list.length > _shownPaid) ...[
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      _AllPaidPage(requests: list, profile: widget.profile),
                ),
              ),
              child: Text(l10n.seeAllPaid(list.length)),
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

/// Every paid request (opened from See all).
class _AllPaidPage extends StatelessWidget {
  const _AllPaidPage({required this.requests, required this.profile});
  final List<AdminRequest> requests;
  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.paidHistory)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: requests.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => AdminRequestCard(
                request: requests[i],
                onTap: () => openRequest(context, requests[i].id, profile),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
