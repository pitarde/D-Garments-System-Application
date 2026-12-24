import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/connection/connection.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/auth_frame.dart';
import '../../../core/widgets/common.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../auth_controller.dart';
import '../data/models.dart';
import 'signup_screen.dart';

/// Forgot password, also used to make a first password (accounts are created
/// without one). Step 1: the registered Gmail gets an emailed code.
/// Step 2: code + new password (Ken's rule: 12+, a capital, a special
/// character), then the user is signed in.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.email = ''});
  final String email;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailForm = GlobalKey<FormState>();
  final _codeForm = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _codeSent = false;
  bool _hide = true;
  bool _busy = false;
  AppError? _error;

  @override
  void dispose() {
    for (final c in [_email, _code, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _cleanEmail => _email.text.trim().toLowerCase();

  Future<void> _run(Future<void> Function() action) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode({bool again = false}) async {
    if (!again && !_emailForm.currentState!.validate()) return;
    await _run(() async {
      await ref
          .read(authControllerProvider.notifier)
          .sendResetCode(_cleanEmail);
      if (!mounted) return;
      setState(() => _codeSent = true);
      if (again) {
        ref.read(toastProvider.notifier).show((l10n) => l10n.codeResent);
      }
    });
  }

  Future<void> _save() async {
    if (!_codeForm.currentState!.validate()) return;
    await _run(() async {
      await ref
          .read(authControllerProvider.notifier)
          .resetPassword(_cleanEmail, _code.text.trim(), _password.text);
      // Signed in (or signed out with a notice): back to the app's first screen.
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final errorBox = _error == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: NoticeBox(errorText(l10n, _error!), kind: BadgeKind.error),
          );

    if (!_codeSent) {
      return AuthFrame(
        key: const ValueKey('reset-email'),
        showBack: true,
        title: l10n.resetTitle,
        subtitle: l10n.resetSubtitle,
        body: Form(
          key: _emailForm,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              errorBox,
              Text(
                l10n.resetEmailBody,
                style: const TextStyle(color: Brand.muted),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                maxLength: FieldLimits.email,
                buildCounter: nearLimitCounter,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: l10n.gmailLabel,
                  prefixIcon: const Icon(Icons.mail_outline),
                ),
                onFieldSubmitted: (_) => _sendCode(),
                validator: (v) {
                  final t = (v ?? '').trim().toLowerCase();
                  if (t.isEmpty) return l10n.fieldRequired;
                  return SignupRules.gmail.hasMatch(t)
                      ? null
                      : l10n.gmailInvalid;
                },
              ),
            ],
          ),
        ),
        primary: MainButton(
          label: l10n.sendCode,
          busy: _busy,
          onPressed: _sendCode,
        ),
        secondary: [
          // Not when opened from Profile > Change password (signed in).
          if (ref.watch(signedInUserIdProvider) == null)
            Center(
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: Brand.tealText),
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text(l10n.backToLogin),
              ),
            ),
        ],
      );
    }

    final p = _password.text;
    Widget rule(bool ok, String text) => Padding(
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
    Widget eye() => IconButton(
      tooltip: _hide ? l10n.showPassword : l10n.hidePassword,
      icon: Icon(
        _hide ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      ),
      onPressed: () => setState(() => _hide = !_hide),
    );

    return AuthFrame(
      key: const ValueKey('reset-code'),
      showBack: true,
      title: l10n.resetTitle,
      subtitle: l10n.resetSubtitle,
      body: Form(
        key: _codeForm,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              errorBox,
              NoticeBox(l10n.codeSent(_cleanEmail)),
              const SizedBox(height: 16),
              TextFormField(
                controller: _code,
                maxLength: FieldLimits.code,
                buildCounter: nearLimitCounter,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: InputDecoration(
                  labelText: l10n.codeLabel,
                  prefixIcon: const Icon(Icons.pin_outlined),
                ),
                validator: (v) =>
                    (v ?? '').trim().length < 6 ? l10n.codeRequired : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                maxLength: FieldLimits.password,
                buildCounter: nearLimitCounter,
                obscureText: _hide,
                autofillHints: const [AutofillHints.newPassword],
                decoration: InputDecoration(
                  labelText: l10n.newPasswordLabel,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: eye(),
                ),
                onChanged: (_) => setState(() {}),
                validator: (v) =>
                    PasswordRules.ok(v ?? '') ? null : l10n.weakPassword,
              ),
              const SizedBox(height: 8),
              rule(PasswordRules.longEnough(p), l10n.ruleLength),
              rule(PasswordRules.hasUpper(p), l10n.ruleCapital),
              rule(PasswordRules.hasSpecial(p), l10n.ruleSpecial),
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
        label: l10n.savePasswordAndSignIn,
        busy: _busy,
        onPressed: _save,
      ),
      secondary: [
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: _busy ? null : () => _sendCode(again: true),
                child: Text(l10n.sendNewCode, textAlign: TextAlign.center),
              ),
            ),
            Expanded(
              child: TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _codeSent = false;
                        _error = null;
                        _code.clear();
                      }),
                child: Text(
                  l10n.useDifferentEmail,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
