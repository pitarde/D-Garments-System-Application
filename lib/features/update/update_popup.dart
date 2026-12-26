import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/popups.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/data/models.dart';
import 'app_update.dart';
import 'update_controller.dart';

/// Check for updates, from Profile (Ken, 2026-12-26).
Future<void> showUpdateCheck(BuildContext context) => showRedesignPopup<void>(
  context,
  dismissible: true,
  child: const UpdatePopup(),
);

/// Looks for a newer version at once: it is the newest, there is a new one
/// (what is new, and Download), or it could not be checked (Try again).
class UpdatePopup extends ConsumerStatefulWidget {
  const UpdatePopup({super.key});

  @override
  ConsumerState<UpdatePopup> createState() => _UpdatePopupState();
}

class _UpdatePopupState extends ConsumerState<UpdatePopup> {
  String? _installed;
  AppUpdate? _update;
  AppError? _error;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    if (_error != null) setState(() => _error = null);
    try {
      final installed = await ref.read(installedVersionProvider.future);
      final update = await ref.read(latestUpdateProvider)();
      if (!mounted) return;
      setState(() {
        _installed = installed;
        _update = update;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e is AppException ? e.error : AppError.generic);
    }
  }

  /// The strip at the top of the app takes over from here.
  void _go() {
    final c = ref.read(updateControllerProvider.notifier);
    final now = ref.read(updateControllerProvider);
    if (now is UpdateReady && now.version == _update!.version) {
      c.install();
    } else {
      c.download(_update!);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final update = _update;
    final now = ref.watch(updateControllerProvider);
    final running = now is UpdateDownloading || now is UpdateInstalling;
    final ready = now is UpdateReady && now.version == update?.version;
    final newer = update != null && update.newerThan(_installed!);
    final title = _error == null && newer
        ? l10n.updateNewTitle
        : l10n.updateCheck;
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PopupHeader(title),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              child: Semantics(
                liveRegion: true,
                child: _error != null
                    ? NoticeBox(
                        _error == AppError.noInternet
                            ? l10n.errorNoInternet
                            : l10n.updateFailed,
                        kind: BadgeKind.error,
                      )
                    : update == null
                    // A circle here, not grey shapes (Ken, 2026-12-26).
                    ? SizedBox(
                        height: 64,
                        child: Center(
                          child: CircularProgressIndicator(
                            semanticsLabel: l10n.updateChecking,
                          ),
                        ),
                      )
                    : newer
                    ? _New(update: update, installed: _installed!)
                    : _Newest(version: _installed!),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_error != null)
            PopupActions(
              cancelLabel: l10n.closeLabel,
              label: l10n.tryAgain,
              onPressed: _check,
            )
          else if (newer && !running)
            PopupActions(
              cancelLabel: l10n.updateLater,
              label: ready ? l10n.updateNow : l10n.updateDownload,
              onPressed: _go,
            )
          else
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.ok),
            ),
        ],
      ),
    );
  }
}

class _Newest extends StatelessWidget {
  const _Newest({required this.version});
  final String version;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return NoticeBox(
      l10n.updateNone(version),
      kind: BadgeKind.ok,
      icon: Icons.check_circle_outline,
    );
  }
}

class _New extends StatelessWidget {
  const _New({required this.update, required this.installed});
  final AppUpdate update;
  final String installed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final notes = update.notesIn(Localizations.localeOf(context).languageCode);
    final body = t.bodyMedium?.copyWith(color: Brand.ink, height: 1.4);
    Widget row(String label, String value, {bool strong = false}) => Row(
      children: [
        Expanded(
          child: Text(label, style: body?.copyWith(color: Brand.muted)),
        ),
        Text(
          value,
          style: (strong ? t.titleLarge : t.bodyMedium)?.copyWith(
            color: Brand.navy,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Brand.softBlue,
            border: Border.all(color: Brand.softBlueLine),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              row(l10n.updateNewVersion, update.version, strong: true),
              const SizedBox(height: 4),
              row(l10n.updateYourVersion, installed),
            ],
          ),
        ),
        if (notes.isNotEmpty) ...[
          const SizedBox(height: 14),
          Semantics(
            header: true,
            child: Text(
              l10n.updateWhatsNew,
              style: t.titleSmall?.copyWith(
                color: Brand.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          for (final line in notes)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(child: Text('•  ', style: body)),
                  Expanded(child: Text(line, style: body)),
                ],
              ),
            ),
        ],
        const SizedBox(height: 14),
        // Work not sent yet is only on this phone.
        Text(
          l10n.updateHow,
          style: t.bodySmall?.copyWith(color: Brand.muted, height: 1.4),
        ),
      ],
    );
  }
}
