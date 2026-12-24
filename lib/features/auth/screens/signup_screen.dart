import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/ph_mobile.dart';
import '../../../core/startup/backend_ready.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/auth_frame.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../legal/legal_page.dart';
import '../data/device_store.dart';
import '../data/models.dart';
import '../data/repositories.dart';
import 'request_status_screen.dart';

/// The job roles for the sign-up form. Waits until Supabase has started
/// (it starts in the background) and gives up after 15 s, so the screen shows
/// "Could not load … Try again" instead of loading forever (Ken, 2026-12-17).
final signupJobRolesProvider = FutureProvider.autoDispose<List<JobRole>>((
  ref,
) async {
  await ref.read(backendReadyProvider.future);
  return ref
      .read(signupRepositoryProvider)
      .jobRoles()
      .timeout(
        const Duration(seconds: 15),
        onTimeout: () => throw const AppException(AppError.noInternet),
      );
});

/// Validation rules shared with tests (the database checks the same things).
abstract final class SignupRules {
  static final gmail = RegExp(r'^[a-z0-9._%+-]+@(gmail|googlemail)\.com$');
}

/// Sign-up request form (sent to the Super Admin). No login needed.
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _mobile = TextEditingController();
  final _address = TextEditingController();
  WorkerType? _workerType;
  String? _jobRoleId;
  bool _sending = false;
  AppError? _error;

  @override
  void dispose() {
    for (final c in [_name, _email, _mobile, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    // The job role list may have failed to load: it shows its own message
    // and "Try again", so never send without a job role.
    if (_workerType == null || _jobRoleId == null) return;
    setState(() => _sending = true);
    try {
      final ref0 = await ref
          .read(signupRepositoryProvider)
          .submit(
            SignupForm(
              fullName: _name.text.trim(),
              email: _email.text.trim().toLowerCase(),
              mobileNo: _mobile.text.trim(),
              address: _address.text.trim(),
              workerType: _workerType!,
              jobRoleId: _jobRoleId!,
            ),
          );
      await ref.read(deviceStoreProvider).saveSignupRequest(ref0);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const RequestStatusScreen(justSent: true),
        ),
      );
    } on AppException catch (e) {
      setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final roles = ref.watch(signupJobRolesProvider);
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l10n.fieldRequired : null;

    return AuthFrame(
      showBack: true,
      title: l10n.signupTitle,
      subtitle: l10n.signupSubtitle,
      body: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) ...[
              NoticeBox(errorText(l10n, _error!), kind: BadgeKind.error),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _name,
              maxLength: FieldLimits.name,
              buildCounter: nearLimitCounter,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.person_outline),
                labelText: l10n.fullNameLabel,
                hintText: l10n.fullNameHint,
              ),
              validator: (v) =>
                  required(v) ??
                  (v!.trim().length < 2 ? l10n.nameInvalid : null),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _email,
              maxLength: FieldLimits.email,
              buildCounter: nearLimitCounter,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.mail_outline),
                labelText: l10n.gmailLabel,
                hintText: l10n.gmailHint,
              ),
              validator: (v) =>
                  required(v) ??
                  (SignupRules.gmail.hasMatch(v!.trim().toLowerCase())
                      ? null
                      : l10n.gmailInvalid),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _mobile,
              maxLength: FieldLimits.mobile,
              buildCounter: noCounter,
              keyboardType: TextInputType.phone,
              inputFormatters: const [PhMobileFormatter()],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.smartphone),
                labelText: l10n.mobileLabel,
                hintText: l10n.mobileHint,
              ),
              validator: (v) =>
                  required(v) ??
                  (PhMobile.isValid(v!.trim()) ? null : l10n.mobileInvalid),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _address,
              maxLength: FieldLimits.address,
              buildCounter: nearLimitCounter,
              textCapitalization: TextCapitalization.sentences,
              keyboardType: TextInputType.streetAddress,
              textInputAction: TextInputAction.done,
              // One line, the same size as Full name (Ken, 2026-12-17).
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.location_on_outlined),
                labelText: l10n.addressLabel,
              ),
              validator: (v) =>
                  required(v) ??
                  (v!.trim().length < 3 ? l10n.addressInvalid : null),
            ),
            const SizedBox(height: 10),
            AppDropdown<WorkerType>(
              icon: Icons.home_work_outlined,
              arrow: Icons.expand_more,
              label: l10n.workerTypeLabel,
              hint: l10n.chooseOption,
              value: _workerType,
              options: [
                (WorkerType.inside, l10n.workerInside),
                (WorkerType.outside, l10n.workerOutside),
              ],
              onChanged: (v) => setState(() => _workerType = v),
              validator: (v) => v == null ? l10n.fieldRequired : null,
            ),
            const SizedBox(height: 10),
            roles.when(
              data: (list) => AppDropdown<String>(
                icon: Icons.business_center_outlined,
                arrow: Icons.expand_more,
                label: l10n.jobRoleLabel,
                hint: l10n.chooseOption,
                value: _jobRoleId,
                options: [for (final r in list) (r.id, r.name)],
                onChanged: (v) => setState(() => _jobRoleId = v),
                validator: (v) => v == null ? l10n.fieldRequired : null,
              ),
              loading: () => const Skeleton(heights: [56], radius: 12),
              error: (e, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NoticeBox(
                    // Debug builds also show the technical reason (for Ken/Claude).
                    kDebugMode
                        ? '${l10n.jobRolesLoadFailed}\n($e)'
                        : l10n.jobRolesLoadFailed,
                    kind: BadgeKind.error,
                  ),
                  TextButton(
                    onPressed: () => ref.invalidate(signupJobRolesProvider),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            LegalNotice(text: l10n.legalSignup),
          ],
        ),
      ),
      // Same look as the Log in button.
      // Always tappable (not greyed out while the job roles load); a missing
      // job role is reported by the form.
      primary: MainButton(
        label: l10n.submitRequest,
        busy: _sending,
        onPressed: _submit,
      ),
      secondary: [
        // Same look as "Don't have an account? Sign up" on the login screen.
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.alreadyHaveAccount,
              style: const TextStyle(color: Brand.muted),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                foregroundColor: Brand.tealText,
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
              child: Text(l10n.signIn),
            ),
          ],
        ),
      ],
    );
  }
}
