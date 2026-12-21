import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/connection/connection.dart';
import '../../../core/widgets/common.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/output_models.dart';
import '../output_controller.dart';
import 'output_widgets.dart';

/// The round Request payment button (Your Output, Ken 2026-12-19). Sends
/// every timed-out unpaid day to Dina after asking. When it cannot be sent
/// (a request is still open, or nothing is recorded yet) a short message
/// says why instead.
Future<void> askForPayment(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final s = ref.read(outputControllerProvider);
  final c = ref.read(outputControllerProvider.notifier);
  if (s.requesting) return;
  if (!c.canRequest) {
    final open = s.openRequest != null;
    ref
        .read(toastProvider.notifier)
        .show((l10n) => open ? l10n.waitForPayment : l10n.nothingToRequest);
    return;
  }
  final catalog = ref.read(outputCatalogProvider);
  final days = s.requestableDays;
  var amount = 0.0;
  for (final d in days) {
    amount += Earnings.of(d.entries, catalog).total;
  }
  final body = [
    l10n.requestBody(l10n.dayCount(days.length), formatPeso(amount)),
    if (s.today.status == DayStatus.recording) l10n.todayNotIncluded,
  ].join('\n\n');
  final ok = await confirmSideBySide(
    context,
    title: l10n.requestTitle,
    body: body,
    confirmLabel: l10n.submitRequest,
  );
  if (ok && context.mounted) await c.requestPayment();
}
