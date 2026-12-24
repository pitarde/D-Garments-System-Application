import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/connection/connection.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/auth_frame.dart';
import '../../../core/widgets/common.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../legal/legal_page.dart';
import '../auth_controller.dart';
import '../data/models.dart';

/// Make your own password: shown right after the first sign-in, which is with
/// Google (Ken, 2026-12-24) – no way around it except Log out. Changing it later is a pop-up in Profile
/// (`change_password_popup.dart`).
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _hide = true;
  bool _busy = false;
  AppError? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final wrong = _form.currentState!.validateGranularly();
    if (wrong.isNotEmpty) {
      // The box to correct may be below the edge of a small phone.
      // Scroll once its error line is there too.
      final box = wrong.first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (box.mounted) {
          Scrollable.ensureVisible(box.context, alignment: .5);
        }
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .makeOwnPassword(_password.text);
      if (!mounted) return;
      // The app moves on to Home by itself (the mark is cleared).
      ref.read(toastProvider.notifier).show((l10n) => l10n.passwordChangedDone);
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
      canPop: false,
      child: AuthFrame(
        shortHeader: true,
        title: l10n.mustChangeTitle,
        subtitle: l10n.mustChangeBody,
        body: Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null) ...[
                  NoticeBox(errorText(l10n, _error!), kind: BadgeKind.error),
                  const SizedBox(height: 16),
                ],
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
                // An admin's account is made in the portal, without Sign up.
                const SizedBox(height: 12),
                LegalNotice(text: l10n.legalFirstUse),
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
          TextButton(
            onPressed: _busy ? null : _logOut,
            style: TextButton.styleFrom(foregroundColor: Brand.error),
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
