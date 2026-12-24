import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/connection/connection.dart';
import '../../core/format/ph_mobile.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_bar.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/popups.dart';
import '../../core/widgets/screen_frame.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../auth/data/models.dart';
import '../auth/screens/change_password_popup.dart';
import '../output/output_controller.dart';
import '../output/widgets/output_widgets.dart';

/// Dina's Profile, opened from the round button over her tabs. It follows
/// her saved profile and closes itself when she is logged out.
class AdminProfilePage extends ConsumerWidget {
  const AdminProfilePage({super.key, required this.profile});
  final Profile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(signedInUserIdProvider, (_, id) {
      if (id != profile.id) Navigator.of(context).popUntil((r) => r.isFirst);
    });
    final s = ref.watch(authControllerProvider);
    return ProfileScreen(
      profile: s is SignedIn && s.profile.id == profile.id
          ? s.profile
          : profile,
    );
  }
}

/// My profile (GPT's redesign, 2026-12-23), for employees and Dina: they
/// edit only mobile, address, payment method, GCash number and language
/// (Ken's rule). These are one draft, kept with Save changes. Change
/// password and Log out are separate and open a pop-up.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, required this.profile, this.navigationBar});
  final Profile profile;

  /// The employees' tabs. Null for Dina: her Profile is a full page with an
  /// X (Ken, 2026-12-23).
  final Widget? navigationBar;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _mobile = TextEditingController();
  final _address = TextEditingController();
  final _gcash = TextEditingController();
  late PaymentMethod _payment;
  late String _language;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load(widget.profile);
  }

  void _load(Profile p) {
    _mobile.text = PhMobile.show(p.mobileNo);
    _address.text = p.address ?? '';
    _gcash.text = PhMobile.show(p.gcashNo);
    _payment = p.paymentMethod;
    _language = p.language;
  }

  /// Whether the boxes differ from the saved profile [p].
  bool _differs(Profile p) =>
      _mobile.text.trim() != PhMobile.show(p.mobileNo) ||
      _address.text.trim() != (p.address ?? '') ||
      _payment != p.paymentMethod ||
      (_payment == PaymentMethod.gcash &&
          _gcash.text.trim() != PhMobile.show(p.gcashNo)) ||
      _language != p.language;

  /// After a pull-down (or the Super Admin's change) brings a newer
  /// profile, the boxes show it – unless there are changes not saved yet.
  @override
  void didUpdateWidget(ProfileScreen old) {
    super.didUpdateWidget(old);
    if (_saving || identical(widget.profile, old.profile)) return;
    if (!_differs(old.profile)) _load(widget.profile);
  }

  /// Messages show as a toast (Ken, 2026-12-20).
  void _toast(String Function(AppLocalizations l10n) text) =>
      ref.read(toastProvider.notifier).show(text);

  @override
  void dispose() {
    _mobile.dispose();
    _address.dispose();
    _gcash.dispose();
    super.dispose();
  }

  Future<void> _save() async {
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
      if (!mounted) return;
      // What the server saved is the new starting point.
      final now = ref.read(authControllerProvider);
      if (now is SignedIn) _load(now.profile);
      _toast((l10n) => l10n.profileSaved);
    } on AppException catch (e) {
      if (mounted) _toast((l10n) => errorText(l10n, e.error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _chooseLanguage() async {
    final picked = await showRedesignPopup<String>(
      context,
      dismissible: true,
      fadeOut: true,
      child: _LanguagePopup(current: _language),
    );
    if (picked != null && mounted) setState(() => _language = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final base = Theme.of(context);
    final p = widget.profile;
    final isAdmin = p.role == UserRole.admin;

    return ScreenFrame(
      redesigned: true,
      actionsBar: true,
      appBar: widget.navigationBar == null
          ? const CloseBar()
          : BrandBar(
              action: NoticesButton(
                count: ref.watch(
                  outputControllerProvider.select((s) => s.unreadNotices),
                ),
                round: true,
              ),
            ),
      bottomNavigationBar: widget.navigationBar,
      // Not real time (Ken): pull down to get account changes.
      onRefresh: () =>
          ref.read(authControllerProvider.notifier).reloadProfile(),
      title: l10n.profileTitle,
      subtitle: isAdmin ? l10n.profileSubtitleAdmin : l10n.profileSubtitle,
      body: Theme(
        data: redesignTheme(base),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _IdentityCard(profile: p),
            const SizedBox(height: 14),
            _WhiteCard(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(15, 14, 15, 15),
                child: _fields(l10n, isAdmin),
              ),
            ),
            const SizedBox(height: 14),
            _WhiteCard(
              child: Column(
                children: [
                  _ActionRow(
                    label: l10n.languageLabel,
                    value: _language == 'fil' ? l10n.filipino : l10n.english,
                    onTap: _saving ? null : _chooseLanguage,
                  ),
                  const Divider(height: 1, color: Brand.line),
                  _ActionRow(
                    label: l10n.changePasswordTitle,
                    onTap: () => showChangePassword(context, p.email),
                  ),
                  const Divider(height: 1, color: Brand.line),
                  // Red, apart from the main button, and it always asks.
                  _ActionRow(
                    label: l10n.logout,
                    color: Brand.error,
                    onTap: () => confirmAndLogOut(
                      context,
                      ref.read(authControllerProvider.notifier).logOut,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      primary: Theme(
        data: redesignTheme(base, buttonHeight: 52),
        child: MainButton(
          label: l10n.saveChanges,
          busy: _saving,
          onPressed: _differs(p) ? _save : null,
        ),
      ),
    );
  }

  Widget _fields(AppLocalizations l10n, bool isAdmin) {
    const digits = [PhMobileFormatter()];
    InputDecoration box([String? hint]) =>
        InputDecoration(fillColor: Colors.white, hintText: hint);
    return Form(
      key: _form,
      // Typing turns Save changes on (or off again).
      onChanged: () => setState(() {}),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeading(
            isAdmin ? l10n.contactDetails : l10n.contactPreferences,
          ),
          FieldLabel(l10n.mobileLabel),
          Semantics(
            label: l10n.mobileLabel,
            child: TextFormField(
              key: const ValueKey('profile-mobile'),
              controller: _mobile,
              enabled: !_saving,
              maxLength: FieldLimits.mobile,
              buildCounter: noCounter,
              keyboardType: TextInputType.phone,
              inputFormatters: digits,
              decoration: box(l10n.mobileHint),
              validator: (v) =>
                  (v == null || v.trim().isEmpty || PhMobile.isValid(v.trim()))
                  ? null
                  : l10n.mobileInvalid,
            ),
          ),
          FieldLabel(l10n.addressLabel),
          Semantics(
            label: l10n.addressLabel,
            child: TextFormField(
              key: const ValueKey('profile-address'),
              controller: _address,
              enabled: !_saving,
              maxLength: FieldLimits.address,
              buildCounter: fullCounter,
              textInputAction: TextInputAction.done,
              decoration: box(),
              validator: (v) =>
                  (v == null || v.trim().isEmpty || v.trim().length >= 3)
                  ? null
                  : l10n.addressInvalid,
            ),
          ),
          // Ken (M2-25): an Admin is not paid through the app, so her
          // profile has no payment method or GCash number.
          if (!isAdmin) ...[
            FieldLabel(l10n.paymentMethodLabel),
            _PaymentChoice(
              label: l10n.paymentMethodLabel,
              value: _payment,
              onChanged: _saving ? null : (v) => setState(() => _payment = v),
            ),
            if (_payment == PaymentMethod.gcash) ...[
              FieldLabel(l10n.gcashLabel),
              Semantics(
                label: l10n.gcashLabel,
                child: TextFormField(
                  key: const ValueKey('profile-gcash'),
                  controller: _gcash,
                  enabled: !_saving,
                  maxLength: FieldLimits.gcash,
                  buildCounter: noCounter,
                  keyboardType: TextInputType.phone,
                  inputFormatters: digits,
                  decoration: box(l10n.gcashHint),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.gcashRequired
                      : (PhMobile.isValid(v.trim())
                            ? null
                            : l10n.mobileInvalid),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
      side: const BorderSide(color: Brand.line),
    ),
    child: child,
  );
}

/// Who this is: initials, name, Gmail, role and work details (read-only).
class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.profile});
  final Profile profile;

  /// "Maria Clara Reyes" -> "MR".
  static String initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.first.isEmpty) return '?';
    final first = words.first.characters.first;
    final last = words.length > 1 ? words.last.characters.first : '';
    return '$first$last'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final p = profile;
    final facts = <(String, String)>[
      (
        l10n.roleLabel,
        p.role == UserRole.admin ? l10n.roleAdmin : l10n.roleEmployee,
      ),
      if (p.workerType != null)
        (
          l10n.workLocation,
          p.workerType == WorkerType.inside
              ? l10n.workerInside
              : l10n.workerOutside,
        ),
      if (p.jobRoleName != null) (l10n.jobRoleLabel, p.jobRoleName!),
    ];
    final muted = t.bodyMedium?.copyWith(color: Brand.muted);
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 8),
      decoration: BoxDecoration(
        color: Brand.softBlue,
        border: Border.all(color: Brand.softBlueLine),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initials(p.fullName),
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(
                      color: Brand.navy,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.fullName,
                      style: t.titleMedium?.copyWith(
                        color: Brand.navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(p.email, style: muted),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          for (final (label, value) in facts) ...[
            const Divider(height: 1, color: Brand.softBlueLine),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: t.bodyMedium?.copyWith(
                        color: Brand.navy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Cash | GCash, each always with its own icon; the chosen one is teal.
class _PaymentChoice extends StatelessWidget {
  const _PaymentChoice({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final PaymentMethod value;
  final ValueChanged<PaymentMethod>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget option(PaymentMethod m, IconData icon, String text) {
      final on = m == value;
      final color = on ? Brand.tealInk : Brand.muted;
      return Expanded(
        child: Semantics(
          inMutuallyExclusiveGroup: true,
          checked: on,
          child: Material(
            color: on ? Brand.softTeal : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            child: InkWell(
              borderRadius: BorderRadius.circular(9),
              onTap: onChanged == null ? null : () => onChanged!(m),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 20, color: color),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        text,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      label: label,
      explicitChildNodes: true,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Brand.background,
          border: Border.all(color: Brand.line),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            option(
              PaymentMethod.cash,
              Icons.payments_outlined,
              l10n.paymentCash,
            ),
            const SizedBox(width: 4),
            option(PaymentMethod.gcash, Icons.phone_android, l10n.paymentGcash),
          ],
        ),
      ),
    );
  }
}

/// Language, Change password, Log out: a full-width row with a chevron.
class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.label,
    required this.onTap,
    this.value,
    this.color = Brand.navy,
  });
  final String label;
  final String? value;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 8, 9, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: t.titleSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (value != null)
                  Text(
                    value!,
                    style: t.bodyMedium?.copyWith(color: Brand.muted),
                  ),
                const SizedBox(width: 5),
                const Icon(Icons.chevron_right, color: Brand.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// English or Filipino. Choosing one only changes the draft; the app
/// switches when Save changes is tapped.
class _LanguagePopup extends StatelessWidget {
  const _LanguagePopup({required this.current});
  final String current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PopupHeader(l10n.chooseLanguage),
          const SizedBox(height: 10),
          for (final (code, name) in [
            ('en', l10n.english),
            ('fil', l10n.filipino),
          ]) ...[
            if (code == 'fil') const SizedBox(height: 6),
            Semantics(
              selected: code == current,
              child: OutlinedButton(
                style: code == current
                    ? OutlinedButton.styleFrom(
                        backgroundColor: Brand.softTeal,
                        foregroundColor: Brand.tealInk,
                        side: const BorderSide(color: Color(0xFFBDDFD6)),
                      )
                    : null,
                onPressed: () => Navigator.pop(context, code),
                child: Text(name),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
