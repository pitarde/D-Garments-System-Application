import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/common.dart';
import '../../core/widgets/screen_frame.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/screens/change_password_screen.dart';
import '../auth/auth_controller.dart';
import '../auth/data/models.dart';
import '../auth/screens/signup_screen.dart';

/// My profile: employees edit only mobile, address, payment method, GCash
/// number and language (Ken's rule). Everything else is read-only.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({
    super.key,
    required this.profile,
    required this.navigationBar,
  });
  final Profile profile;
  final Widget navigationBar;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _mobile = TextEditingController(
    text: widget.profile.mobileNo ?? '',
  );
  late final _address = TextEditingController(
    text: widget.profile.address ?? '',
  );
  late final _gcash = TextEditingController(text: widget.profile.gcashNo ?? '');
  late PaymentMethod _payment = widget.profile.paymentMethod;
  late String _language = widget.profile.language;
  bool _saving = false;
  AppError? _error;
  bool _saved = false;

  @override
  void dispose() {
    _mobile.dispose();
    _address.dispose();
    _gcash.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _error = null;
      _saved = false;
    });
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .saveProfile(
            mobileNo: _mobile.text.trim(),
            address: _address.text.trim(),
            paymentMethod: _payment,
            gcashNo: _payment == PaymentMethod.gcash
                ? _gcash.text.trim()
                : null,
            language: _language,
          );
      if (mounted) setState(() => _saved = true);
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = widget.profile;
    final readOnly = <(String, String)>[
      (l10n.nameLabel, p.fullName),
      (l10n.gmailLabel, p.email),
      (
        l10n.roleLabel,
        p.role == UserRole.admin ? l10n.roleAdmin : l10n.roleEmployee,
      ),
      if (p.workerType != null)
        (
          l10n.workerTypeLabel,
          p.workerType == WorkerType.inside
              ? l10n.workerInside
              : l10n.workerOutside,
        ),
      if (p.jobRoleName != null) (l10n.jobRoleLabel, p.jobRoleName!),
    ];

    return ScreenFrame(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      bottomNavigationBar: widget.navigationBar,
      title: l10n.profileTitle,
      subtitle: l10n.profileSubtitle,
      body: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) ...[
              NoticeBox(errorText(l10n, _error!), kind: BadgeKind.error),
              const SizedBox(height: 12),
            ],
            if (_saved) ...[
              NoticeBox(l10n.profileSaved, kind: BadgeKind.ok),
              const SizedBox(height: 12),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (label, value) in readOnly)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                label,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                value,
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 8),
                    NoticeBox(l10n.profileReadOnlyNote),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _mobile,
              maxLength: FieldLimits.mobile,
              buildCounter: nearLimitCounter,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9 +()-]')),
              ],
              decoration: InputDecoration(
                labelText: l10n.mobileLabel,
                hintText: l10n.mobileHint,
              ),
              validator: (v) =>
                  (v == null ||
                      v.trim().isEmpty ||
                      SignupRules.mobile.hasMatch(v.trim()))
                  ? null
                  : l10n.mobileInvalid,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _address,
              maxLength: FieldLimits.address,
              buildCounter: nearLimitCounter,
              maxLines: 2,
              decoration: InputDecoration(labelText: l10n.addressLabel),
              validator: (v) =>
                  (v == null || v.trim().isEmpty || v.trim().length >= 3)
                  ? null
                  : l10n.addressInvalid,
            ),
            const SizedBox(height: 14),
            Semantics(
              header: true,
              child: Text(
                l10n.paymentMethodLabel,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<PaymentMethod>(
              segments: [
                ButtonSegment(
                  value: PaymentMethod.cash,
                  label: Text(l10n.paymentCash),
                  icon: const Icon(Icons.payments_outlined),
                ),
                ButtonSegment(
                  value: PaymentMethod.gcash,
                  label: Text(l10n.paymentGcash),
                  icon: const Icon(Icons.phone_android),
                ),
              ],
              selected: {_payment},
              onSelectionChanged: (s) => setState(() => _payment = s.first),
            ),
            if (_payment == PaymentMethod.gcash) ...[
              const SizedBox(height: 14),
              TextFormField(
                controller: _gcash,
                maxLength: FieldLimits.gcash,
                buildCounter: nearLimitCounter,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9 +()-]')),
                ],
                decoration: InputDecoration(
                  labelText: l10n.gcashLabel,
                  hintText: l10n.gcashHint,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.gcashRequired
                    : (SignupRules.mobile.hasMatch(v.trim())
                          ? null
                          : l10n.mobileInvalid),
              ),
            ],
            const SizedBox(height: 14),
            AppDropdown<String>(
              label: l10n.languageLabel,
              value: _language,
              options: [('en', l10n.english), ('fil', l10n.filipino)],
              onChanged: (v) => setState(() => _language = v ?? 'en'),
            ),
            // Separate from "Save changes": changing the password is its own
            // action on its own screen (Ken, 2026-12-17).
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.lock_reset),
              label: Text(l10n.changePasswordTitle),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
              ),
            ),
          ],
        ),
      ),
      primary: MainButton(
        label: l10n.saveChanges,
        busy: _saving,
        onPressed: _save,
      ),
    );
  }
}
