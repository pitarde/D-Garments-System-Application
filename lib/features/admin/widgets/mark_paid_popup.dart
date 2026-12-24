import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/connection/connection.dart';
import '../../../core/format/ph_mobile.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/popups.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../output/data/output_models.dart';
import '../../output/widgets/output_widgets.dart';
import '../admin_controller.dart';

/// "Mark request as paid?" – full amount, Cash/GCash (from the profile, can
/// be changed), the GCash number and an optional note. True once it is
/// recorded; when that fails the pop-up stays open to try again.
Future<bool> showMarkPaid(
  BuildContext context, {
  required String requestId,
  required String me,
}) async =>
    await showRedesignPopup<bool>(
      context,
      fadeOnly: true,
      child: _MarkPaid(requestId: requestId, me: me),
    ) ??
    false;

class _MarkPaid extends ConsumerStatefulWidget {
  const _MarkPaid({required this.requestId, required this.me});
  final String requestId;
  final String me;

  @override
  ConsumerState<_MarkPaid> createState() => _MarkPaidState();
}

class _MarkPaidState extends ConsumerState<_MarkPaid> {
  late PayMethod _method;
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final s = ref.read(adminControllerProvider);
    _method = s.employee(s.request(widget.requestId).employeeId).method;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pay(String amount, String name) async {
    if (_busy) return;
    setState(() => _busy = true);
    final paid = await ref
        .read(adminControllerProvider.notifier)
        .markPaid(
          requestId: widget.requestId,
          method: _method,
          note: _note.text,
          me: widget.me,
        );
    if (!mounted) return;
    if (paid) {
      ref
          .read(toastProvider.notifier)
          .show((l10n) => l10n.paidSuccess(amount, name));
      Navigator.pop(context, true);
      return;
    }
    setState(() => _busy = false); // the reason shows as a toast
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(adminControllerProvider);
    final r = s.request(widget.requestId);
    final emp = s.employee(r.employeeId);
    final amount = formatPeso(r.total(ref.watch(adminCatalogProvider)));
    final canPay = ref
        .read(adminControllerProvider.notifier)
        .canPay(r, widget.me);
    return PopScope(
      canPop: !_busy,
      // The buttons stay in view; the rest scrolls on a short screen.
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 18, 0, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PopupHeader(l10n.markPaidTitle, locked: _busy),
                    const SizedBox(height: 6),
                    Text(
                      l10n.markPaidBody(amount, emp.name),
                      style: t.bodyMedium?.copyWith(color: Brand.muted),
                    ),
                    FieldLabel(l10n.paymentMethodLabel),
                    ChoiceSwitch<PayMethod>(
                      options: [
                        (PayMethod.cash, l10n.paymentCash),
                        (PayMethod.gcash, l10n.paymentGcash),
                      ],
                      value: _method,
                      onChanged: _busy
                          ? null
                          : (m) => setState(() => _method = m),
                    ),
                    if (_method == PayMethod.gcash) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${l10n.gcashLabel}: '
                        '${emp.gcashNo == null ? l10n.notSet : PhMobile.show(emp.gcashNo)}',
                        style: t.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    FieldLabel(l10n.noteOptional),
                    Semantics(
                      label: l10n.noteOptional,
                      child: TextField(
                        key: const ValueKey('pay-note'),
                        controller: _note,
                        enabled: !_busy,
                        minLines: 2,
                        maxLines: 4,
                        maxLength: FieldLimits.payNote,
                        buildCounter: nearLimitCounter,
                        decoration: InputDecoration(hintText: l10n.noteHint),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
              child: PopupActions(
                cancelLabel: l10n.cancel,
                label: l10n.markAsPaid,
                busy: _busy,
                onPressed: canPay ? () => _pay(amount, emp.name) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
