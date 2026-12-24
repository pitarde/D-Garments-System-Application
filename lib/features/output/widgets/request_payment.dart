import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/data/models.dart';
import '../data/output_models.dart';
import '../output_controller.dart';
import 'output_widgets.dart';
import '../../../core/widgets/popups.dart';

/// Asks, then sends every timed-out unpaid day to Dina in one request
/// (GPT's Your Output draft, 2026-12-23). True once it is sent. When it
/// can't be sent the pop-up stays open with the reason, to try again.
Future<bool> askForPayment(BuildContext context) async =>
    await showRedesignPopup<bool>(
      context,
      dismissible: true,
      child: const _RequestPopup(),
    ) ??
    false;

class _RequestPopup extends ConsumerStatefulWidget {
  const _RequestPopup();

  @override
  ConsumerState<_RequestPopup> createState() => _RequestPopupState();
}

class _RequestPopupState extends ConsumerState<_RequestPopup> {
  /// What the person is agreeing to: fixed when the pop-up opens.
  late final List<WorkDay> _days = ref
      .read(outputControllerProvider)
      .requestableDays;
  late final double _amount = totalOfDays(
    _days,
    ref.read(outputCatalogProvider),
  );
  bool _sending = false;
  AppError? _error;

  Future<void> _send() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final error = await ref
        .read(outputControllerProvider.notifier)
        .requestPayment();
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _sending = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final recording =
        ref.watch(outputControllerProvider).today.status == DayStatus.recording;
    final muted = t.bodyMedium?.copyWith(color: Brand.muted);
    return PopScope(
      canPop: !_sending,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PopupHeader(l10n.requestTitle, locked: _sending),
            const SizedBox(height: 6),
            Text(l10n.requestBody, style: muted),
            if (recording) ...[
              const SizedBox(height: 6),
              Text(l10n.todayNotIncluded, style: muted),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                color: Brand.softBlue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.dayCount(_days.length),
                      style: t.bodyLarge?.copyWith(color: Brand.navy),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatPeso(_amount),
                    style: t.titleLarge?.copyWith(
                      color: Brand.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              NoticeBox(
                _error == AppError.noInternet
                    ? l10n.requestFailed
                    : errorText(l10n, _error!),
                kind: BadgeKind.error,
              ),
            ],
            const SizedBox(height: 16),
            PopupActions(
              cancelLabel: l10n.cancel,
              label: l10n.submitRequest,
              busy: _sending,
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}
