import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/device_store.dart';
import '../data/models.dart';
import '../data/repositories.dart';
import 'signup_screen.dart';

final requestStatusProvider = FutureProvider.autoDispose<RegistrationStatus?>((
  ref,
) async {
  final saved = ref.read(deviceStoreProvider).signupRequest();
  if (saved == null) return null;
  return ref.read(signupRepositoryProvider).status(saved);
});

/// "Request sent" and the status of the Sign-up request sent from this phone:
/// Pending, Approved, or Declined with the Super Admin's reason.
class RequestStatusScreen extends ConsumerWidget {
  const RequestStatusScreen({super.key, this.justSent = false});
  final bool justSent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(requestStatusProvider);
    final s = status.value;
    final store = ref.read(deviceStoreProvider);
    void backToStart() => Navigator.of(context).popUntil((r) => r.isFirst);

    Widget primary;
    switch (s?.status) {
      case RequestStatus.approved:
        // Back to the login screen, where both ways to sign in are
        // (password or Google).
        primary = MainButton(
          label: l10n.signIn,
          onPressed: () async {
            await store.clearSignupRequest();
            if (!context.mounted) return;
            backToStart();
          },
        );
      case RequestStatus.deleted:
      case null when status.hasValue:
        primary = FilledButton(
          onPressed: () async {
            await store.clearSignupRequest();
            if (!context.mounted) return;
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const SignupScreen()),
            );
          },
          child: Text(l10n.newRequest),
        );
      default:
        primary = FilledButton.icon(
          icon: const Icon(Icons.refresh),
          label: Text(l10n.refresh),
          onPressed: status.isLoading
              ? null
              : () => ref.invalidate(requestStatusProvider),
        );
    }

    return ScreenFrame(
      appBar: AppBar(
        title: Text(l10n.requestStatusTitle),
        actions: const [LanguageSwitch()],
      ),
      title: justSent ? l10n.requestSentTitle : l10n.requestStatusTitle,
      subtitle: justSent ? l10n.requestSentBody : null,
      body: switch (status) {
        AsyncError(:final error) => NoticeBox(
          errorText(l10n, mapError(error).error),
          kind: BadgeKind.error,
        ),
        AsyncData(value: final v)
            when v == null || v.status == RequestStatus.deleted =>
          NoticeBox(l10n.requestDeletedBody, kind: BadgeKind.info),
        AsyncData(value: final v?) => _StatusCard(status: v),
        _ => const SizedBox(
          height: 160,
          child: Center(child: CircularProgressIndicator()),
        ),
      },
      primary: primary,
      secondary: [
        OutlinedButton(onPressed: backToStart, child: Text(l10n.backToStart)),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status});
  final RegistrationStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final (label, kind, body) = switch (status.status) {
      RequestStatus.approved => (
        l10n.statusApproved,
        BadgeKind.ok,
        l10n.requestApprovedBody,
      ),
      RequestStatus.declined => (
        l10n.statusDeclined,
        BadgeKind.error,
        l10n.requestDeclinedBody,
      ),
      _ => (l10n.statusPending, BadgeKind.pending, l10n.requestPendingBody),
    };
    String? sent;
    if (status.createdAt != null) {
      try {
        sent = DateFormat.yMMMd(locale).format(status.createdAt!);
      } catch (_) {
        sent = DateFormat.yMMMd().format(status.createdAt!);
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    status.fullName ?? '',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                StatusBadge(label, kind: kind),
              ],
            ),
            if (status.email != null) ...[
              const SizedBox(height: 4),
              Text(status.email!),
            ],
            if (sent != null) ...[
              const SizedBox(height: 4),
              Text(
                l10n.submittedOn(sent),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 14),
            Text(body, style: Theme.of(context).textTheme.bodyLarge),
            if (status.status == RequestStatus.declined &&
                status.declineReason != null) ...[
              const SizedBox(height: 12),
              NoticeBox(
                '${l10n.declineReasonLabel}: ${status.declineReason}',
                kind: BadgeKind.error,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
