import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/connection/connection.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/auth_frame.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../legal/legal_page.dart';
import '../auth_controller.dart';
import '../data/device_store.dart';
import '../data/models.dart';
import 'forgot_password_screen.dart';
import 'request_status_screen.dart';
import 'signup_screen.dart';

/// The login screen (redesign 2026-12-22, GPT's "Login Preview v2"): cream
/// header with the logo, then Email + Password, "Use a saved login" /
/// "Forgot password?", Log in, the round Google button and "Don't have an
/// account? Sign up". No guest mode (confirmed rule).
/// Any [notice] is shown as a pop-up: a short bar for "canceled", a dialog
/// for the rest. Wrong password etc. show inline so the typed Gmail stays.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key, this.notice});
  final AppError? notice;

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    final notice = widget.notice;
    if (notice != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showNotice(notice);
      });
    }
  }

  void _showNotice(AppError notice) {
    final l10n = AppLocalizations.of(context);
    if (notice == AppError.canceled) {
      ref.read(toastProvider.notifier).show((l10n) => l10n.signInCanceled);
      return;
    }
    final info = notice == AppError.autoLoggedOut;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
        icon: Icon(
          info ? Icons.info_outline : Icons.error_outline,
          color: info
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.error,
        ),
        title: Text(info ? l10n.signedOutTitle : l10n.signInProblemTitle),
        content: Text(errorText(l10n, notice)),
        actions: [
          FilledButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _hidePassword = true;
  bool _busy = false;
  AppError? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  bool _googleBusy = false;

  Future<void> _googleSignIn() async {
    setState(() => _googleBusy = true);
    try {
      await ref.read(authControllerProvider.notifier).signInWithGoogle();
    } finally {
      // Success or a notice replaces this screen; otherwise show it again.
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  Future<void> _passwordSignIn() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .signInWithPassword(_email.text.trim().toLowerCase(), _password.text);
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // When coming back, refresh: a request may have been sent (show "Check my
  // sign-up request") or cleared (Ken's tests S1-03 / S1-09, 2026-12-17).
  Future<void> _openSignup() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const SignupScreen()));
    if (mounted) setState(() {});
  }

  Future<void> _openRequestStatus() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const RequestStatusScreen()));
    if (mounted) setState(() {});
  }

  void _openReset() => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) =>
          ForgotPasswordScreen(email: _email.text.trim().toLowerCase()),
    ),
  );

  Future<void> _pickSavedLogin() async {
    final store = ref.read(deviceStoreProvider);
    final l10n = AppLocalizations.of(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) {
          final recent = store.recentAccounts();
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.recentAccounts,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    l10n.recentAccountHint,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                for (final a in recent)
                  ListTile(
                    minTileHeight: 56,
                    leading: CircleAvatar(child: Text(_initials(a.name))),
                    title: Text(a.name),
                    subtitle: Text(a.email),
                    onTap: () => Navigator.pop(context, a.email),
                    trailing: IconButton(
                      tooltip: l10n.removeRecent,
                      icon: const Icon(Icons.close),
                      onPressed: () async {
                        await store.forgetAccount(a.email);
                        if (store.recentAccounts().isEmpty && context.mounted) {
                          Navigator.pop(context);
                        } else {
                          setSheet(() {});
                        }
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
    if (!mounted) return;
    setState(() {}); // the list may have changed
    if (picked != null) {
      _email.text = picked;
      _passwordFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = ref.watch(deviceStoreProvider);
    final hasRequest = store.signupRequest() != null;
    final hasRecent = store.recentAccounts().isNotEmpty;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final linkStyle = TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );

    final form = Form(
      key: _form,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _email,
              maxLength: FieldLimits.email,
              buildCounter: nearLimitCounter,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l10n.emailLabel,
                prefixIcon: const Icon(Icons.mail_outline),
              ),
              onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
              validator: (v) {
                final t = (v ?? '').trim().toLowerCase();
                if (t.isEmpty) return l10n.fieldRequired;
                return SignupRules.gmail.hasMatch(t) ? null : l10n.gmailInvalid;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _password,
              maxLength: FieldLimits.password,
              buildCounter: nearLimitCounter,
              focusNode: _passwordFocus,
              obscureText: _hidePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(
                labelText: l10n.passwordLabel,
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _hidePassword
                      ? l10n.showPassword
                      : l10n.hidePassword,
                  icon: Icon(
                    _hidePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                ),
              ),
              onFieldSubmitted: (_) => _passwordSignIn(),
              validator: (v) =>
                  (v ?? '').isEmpty ? l10n.passwordRequired : null,
            ),
            Wrap(
              alignment: hasRecent
                  ? WrapAlignment.spaceBetween
                  : WrapAlignment.end,
              children: [
                if (hasRecent)
                  TextButton(
                    style: linkStyle,
                    onPressed: _busy ? null : _pickSavedLogin,
                    child: Text(l10n.useSavedLogin),
                  ),
                TextButton(
                  style: linkStyle,
                  onPressed: _busy ? null : _openReset,
                  child: Text(l10n.forgotPassword),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 4),
              NoticeBox(errorText(l10n, _error!), kind: BadgeKind.error),
              const SizedBox(height: 8),
            ],
            MainButton(
              label: l10n.login,
              busy: _busy,
              onPressed: _googleBusy ? null : _passwordSignIn,
            ),
          ],
        ),
      ),
    );

    final rest = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(child: Divider()),
            ConstrainedBox(
              // Capped so long translations wrap instead of pushing it off-centre.
              constraints: const BoxConstraints(maxWidth: 200),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  l10n.orContinueWith,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 12),
        _GoogleButton(
          label: l10n.signInWithGoogle,
          busy: _googleBusy,
          onPressed: _busy || _googleBusy ? null : _googleSignIn,
        ),
        const SizedBox(height: 14),
        const Divider(height: 1),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l10n.noAccountYet, style: TextStyle(color: Brand.muted)),
            TextButton(
              onPressed: _openSignup,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                foregroundColor: Brand.tealText,
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
              child: Text(l10n.signUp),
            ),
          ],
        ),
        if (hasRequest)
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: _openRequestStatus,
            child: Text(l10n.checkRequestStatus),
          ),
        const SizedBox(height: 4),
        Text(
          l10n.needHelp,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const LegalNotice(),
      ],
    );

    return AuthFrame(
      title: l10n.login,
      subtitle: l10n.loginSubtitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [form, rest],
      ),
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.take(2).map((p) => p.isEmpty ? '' : p[0].toUpperCase()).join();
  }
}

/// "Sign in with Google": round white button with Google's "G". The label is
/// its tooltip and what screen readers say. The quick way in; Log in
/// (password) is the filled main button.
class _GoogleButton extends StatelessWidget {
  const _GoogleButton({
    required this.label,
    required this.onPressed,
    this.busy = false,
  });
  final String label;
  final VoidCallback? onPressed;

  /// Signing in with Google: a spinner instead of the G, button stays white.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IconButton(
        tooltip: label,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(50),
          backgroundColor: Colors.white,
          disabledBackgroundColor: Colors.white,
          side: const BorderSide(color: Brand.line),
        ),
        onPressed: onPressed,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: busy
              ? SizedBox.square(
                  key: const ValueKey('google-busy'),
                  dimension: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    semanticsLabel: label,
                  ),
                )
              : const SizedBox.square(
                  key: ValueKey('google-label'),
                  dimension: 22,
                  child: CustomPaint(painter: _GoogleGPainter()),
                ),
        ),
      ),
    );
  }
}

/// Google's four-colour "G", drawn so no image file or extra package is needed.
class _GoogleGPainter extends CustomPainter {
  const _GoogleGPainter();

  static const _blue = Color(0xFF4285F4);
  static const _green = Color(0xFF34A853);
  static const _yellow = Color(0xFFFBBC05);
  static const _red = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final stroke = s * 0.22;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (s - stroke) / 2,
    );
    double rad(double deg) => deg * math.pi / 180;
    Paint p(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    // Angles: 0° = right, clockwise. Opening at the upper right.
    canvas.drawArc(rect, rad(0), rad(48), false, p(_blue));
    canvas.drawArc(rect, rad(48), rad(87), false, p(_green));
    canvas.drawArc(rect, rad(135), rad(80), false, p(_yellow));
    canvas.drawArc(rect, rad(215), rad(100), false, p(_red));
    // The blue bar.
    canvas.drawRect(
      Rect.fromLTWH(
        size.width / 2,
        size.height / 2 - stroke / 2,
        rect.right - size.width / 2 + stroke / 2,
        stroke,
      ),
      Paint()..color = _blue,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
