import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../auth_controller.dart';
import '../data/models.dart';
import 'forgot_password_screen.dart';

/// Set a new password while signed in (Ken, 2026-12-17).
/// * [forced]: shown right after signing in with a temporary password from the
///   Super Admin – no way around it except Log out.
/// * otherwise: Profile -> Change password, any time.
/// The new password replaces the old one (also one the Super Admin made).
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key, this.forced = false});
  final bool forced;

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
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
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .changePassword(_old.text, _password.text);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      if (!widget.forced) Navigator.of(context).pop();
      // Forced: the app moves on to Home by itself (the mark is cleared).
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.passwordChangedDone)));
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Forgot the old password: the emailed-code reset (Forgot password).
  void _forgotOld() {
    final s = ref.read(authControllerProvider);
    final email = s is SignedIn ? s.profile.email : '';
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ForgotPasswordScreen(email: email)),
    );
  }

  Future<void> _logOut() => confirmAndLogOut(
    context,
    ref.read(authControllerProvider.notifier).logOut,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = _password.text;
    Widget eye() => IconButton(
      tooltip: _hide ? l10n.showPassword : l10n.hidePassword,
      icon: Icon(
        _hide ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      ),
      onPressed: () => setState(() => _hide = !_hide),
    );

    return PopScope(
      canPop: !widget.forced,
      child: ScreenFrame(
        appBar: AppBar(
          automaticallyImplyLeading: !widget.forced,
          title: Text(
            widget.forced ? l10n.mustChangeTitle : l10n.changePasswordTitle,
          ),
          actions: const [LanguageMenu()],
        ),
        title: widget.forced ? l10n.mustChangeTitle : l10n.changePasswordTitle,
        body: Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NoticeBox(
                  widget.forced ? l10n.mustChangeBody : l10n.changePasswordBody,
                  kind: widget.forced ? BadgeKind.pending : BadgeKind.info,
                ),
                const SizedBox(height: 16),
                if (_error != null) ...[
                  NoticeBox(errorText(l10n, _error!), kind: BadgeKind.error),
                  const SizedBox(height: 16),
                ],
                // 1. Old password – checked before anything changes.
                TextFormField(
                  controller: _old,
                  maxLength: FieldLimits.password,
                  buildCounter: nearLimitCounter,
                  obscureText: _hide,
                  autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(
                    labelText: widget.forced
                        ? l10n.temporaryPasswordLabel
                        : l10n.oldPasswordLabel,
                    prefixIcon: const Icon(Icons.key_outlined),
                    suffixIcon: eye(),
                  ),
                  validator: (v) =>
                      (v ?? '').isEmpty ? l10n.oldPasswordRequired : null,
                ),
                if (!widget.forced)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: _busy ? null : _forgotOld,
                      child: Text(l10n.forgotOldPassword),
                    ),
                  ),
                const SizedBox(height: 8),
                // 2. New password.
                TextFormField(
                  controller: _password,
                  maxLength: FieldLimits.password,
                  buildCounter: nearLimitCounter,
                  obscureText: _hide,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: InputDecoration(
                    labelText: l10n.newPasswordLabel,
                    prefixIcon: const Icon(Icons.lock_outline),
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (v) =>
                      PasswordRules.ok(v ?? '') ? null : l10n.weakPassword,
                ),
                const SizedBox(height: 8),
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
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirm,
                  maxLength: FieldLimits.password,
                  buildCounter: nearLimitCounter,
                  obscureText: _hide,
                  decoration: InputDecoration(
                    labelText: l10n.confirmPasswordLabel,
                    prefixIcon: const Icon(Icons.lock_outline),
                  ),
                  validator: (v) =>
                      v == _password.text ? null : l10n.passwordsDontMatch,
                ),
              ],
            ),
          ),
        ),
        primary: MainButton(
          label: l10n.saveMyPassword,
          busy: _busy,
          onPressed: _save,
        ),
        secondary: [
          if (widget.forced)
            TextButton(
              onPressed: _busy ? null : _logOut,
              child: Text(l10n.logout),
            ),
        ],
      ),
    );
  }
}

/// One line of the password rule checklist (turns green when met).
class PasswordRuleLine extends StatelessWidget {
  const PasswordRuleLine({super.key, required this.ok, required this.text});
  final bool ok;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Icon(
          ok ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 20,
          color: ok
              ? Brand.success
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
