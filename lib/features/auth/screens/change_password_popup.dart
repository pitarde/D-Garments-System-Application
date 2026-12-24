import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/connection/connection.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/popups.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../auth_controller.dart';
import '../data/models.dart';
import 'change_password_screen.dart' show PasswordRuleLine;
import 'forgot_password_screen.dart';

/// Profile -> Change password, any time (GPT's Profile draft, 2026-12-23).
/// The current password is checked before anything changes. "Forgot" goes to
/// the emailed-code reset instead.
Future<void> showChangePassword(BuildContext context, String email) async {
  final forgot = await showRedesignPopup<bool>(
    context,
    fadeOut: true,
    child: const _ChangePassword(),
  );
  if (forgot != true || !context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => ForgotPasswordScreen(email: email)),
  );
}

class _ChangePassword extends ConsumerStatefulWidget {
  const _ChangePassword();

  @override
  ConsumerState<_ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends ConsumerState<_ChangePassword> {
  final _form = GlobalKey<FormState>();
  final _old = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _hide = true;
  bool _busy = false;
  AppError? _error;

  @override
  void dispose() {
    _old.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    AppError? error;
    try {
      await ref
          .read(authControllerProvider.notifier)
          .changePassword(_old.text, _password.text);
    } on AppException catch (e) {
      error = e.error;
    }
    if (!mounted) return;
    if (error == null) {
      ref.read(toastProvider.notifier).show((l10n) => l10n.passwordChangedDone);
      Navigator.pop(context, false);
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = _password.text;

    Widget field(
      String name,
      String label,
      TextEditingController controller,
      String? Function(String?) validator, {
      String? autofill,
      Widget? eye,
    }) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(label),
        Semantics(
          label: label,
          child: TextFormField(
            key: ValueKey(name),
            controller: controller,
            enabled: !_busy,
            maxLength: FieldLimits.password,
            buildCounter: nearLimitCounter,
            obscureText: _hide,
            autofillHints: autofill == null ? null : [autofill],
            decoration: InputDecoration(suffixIcon: eye, errorMaxLines: 3),
            onChanged: (_) => setState(() {}),
            validator: validator,
          ),
        ),
      ],
    );

    return PopScope(
      canPop: !_busy,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PopupHeader(l10n.changePasswordTitle, locked: _busy),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  NoticeBox(errorText(l10n, _error!), kind: BadgeKind.error),
                ],
                field(
                  'old-password',
                  l10n.oldPasswordLabel,
                  _old,
                  (v) => (v ?? '').isEmpty ? l10n.oldPasswordRequired : null,
                  autofill: AutofillHints.password,
                  eye: IconButton(
                    tooltip: _hide ? l10n.showPassword : l10n.hidePassword,
                    icon: Icon(
                      _hide
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () => setState(() => _hide = !_hide),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _busy
                        ? null
                        : () => Navigator.pop(context, true),
                    child: Text(l10n.forgotOldPassword),
                  ),
                ),
                field(
                  'new-password',
                  l10n.newPasswordLabel,
                  _password,
                  (v) => PasswordRules.ok(v ?? '') ? null : l10n.weakPassword,
                  autofill: AutofillHints.newPassword,
                ),
                const SizedBox(height: 6),
                PasswordRuleLine(
                  ok: PasswordRules.longEnough(p),
                  text: l10n.ruleLength,
                ),
                PasswordRuleLine(
                  ok: PasswordRules.hasUpper(p),
                  text: l10n.ruleCapital,
                ),
                PasswordRuleLine(
                  ok: PasswordRules.hasSpecial(p),
                  text: l10n.ruleSpecial,
                ),
                field(
                  'confirm-password',
                  l10n.confirmNewPassword,
                  _confirm,
                  (v) => v == _password.text ? null : l10n.passwordsDontMatch,
                ),
                const SizedBox(height: 18),
                PopupActions(
                  cancelLabel: l10n.cancel,
                  label: l10n.savePassword,
                  busy: _busy,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
