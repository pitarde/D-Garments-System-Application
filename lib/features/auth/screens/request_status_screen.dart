import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/auth_frame.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../auth_controller.dart';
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
        // The first sign-in is with Google (Ken, 2026-12-24): there is no
        // password yet. The login screen is behind the account picker.
        primary = MainButton(
          label: l10n.signInWithGoogle,
          onPressed: () async {
            final auth = ref.read(authControllerProvider.notifier);
            await store.clearSignupRequest();
            if (!context.mounted) return;
            backToStart();
            await auth.signInWithGoogle();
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
        primary = MainButton(
          label: l10n.refresh,
          busy: status.isLoading,
          onPressed: () => ref.invalidate(requestStatusProvider),
        );
    }

    return AuthFrame(
      showBack: true,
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
        AsyncData(value: final v?) => _StatusCard(
          status: v,
          // "Request sent" already says what happens next.
          explain: !justSent || v.status != RequestStatus.pending,
        ),
        _ => const Skeleton(heights: [150]),
      },
      primary: primary,
      secondary: [
        Center(
          child: TextButton(
            style: TextButton.styleFrom(foregroundColor: Brand.tealText),
            onPressed: backToStart,
            child: Text(l10n.backToStart),
          ),
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status, required this.explain});
  final RegistrationStatus status;
  final bool explain;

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

    final t = Theme.of(context).textTheme;
    final muted = t.bodyMedium?.copyWith(color: Brand.muted);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Brand.line),
      ),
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
                    style: t.titleMedium?.copyWith(
                      color: Brand.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                StatusBadge(label, kind: kind),
              ],
            ),
            if (status.email != null) ...[
              const SizedBox(height: 4),
              Text(status.email!, style: muted),
            ],
            if (sent != null) ...[
              const SizedBox(height: 4),
              Text(l10n.submittedOn(sent), style: muted),
            ],
            if (explain) ...[
              const SizedBox(height: 14),
              Text(body, style: t.bodyLarge),
            ],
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
