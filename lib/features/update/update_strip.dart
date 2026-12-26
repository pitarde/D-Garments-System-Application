import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/data/models.dart';
import 'update_controller.dart';
import 'update_installer.dart';

/// The download of an update, above every page: how far it is, then Update
/// (Ken, 2026-12-26). It pushes the page down a little instead of covering
/// it, so the person can go on working. Around the whole app.
class UpdateStrip extends ConsumerStatefulWidget {
  const UpdateStrip({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<UpdateStrip> createState() => _UpdateStripState();
}

class _UpdateStripState extends ConsumerState<UpdateStrip> {
  late final _life = AppLifecycleListener(
    onResume: () => ref.read(updateControllerProvider.notifier).resumed(),
  );

  @override
  void initState() {
    super.initState();
    _life; // starts listening
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(updateControllerProvider);
    final shown = state is! UpdateIdle;
    // The page keeps its place in the tree, so nothing typed gets lost.
    return Column(
      children: [
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: shown
              ? _Strip(state: state)
              : const SizedBox(width: double.infinity),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              var media = MediaQuery.of(context);
              if (shown) {
                // The page is lower and a little shorter now.
                media = media.removePadding(removeTop: true);
                media = media.copyWith(
                  size: Size(media.size.width, box.maxHeight),
                );
              }
              // Its own part for screen readers: a page hides what lies
              // before it, and that would be the strip.
              return Semantics(
                container: true,
                explicitChildNodes: true,
                child: MediaQuery(data: media, child: widget.child),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Strip extends ConsumerWidget {
  const _Strip({required this.state});
  final UpdateState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = ref.read(updateControllerProvider.notifier);
    final t = Theme.of(context).textTheme;
    final (String text, String? action, VoidCallback? run) = switch (state) {
      UpdateIdle() => ('', null, null),
      UpdateDownloading(:final version, :final percent) => (
        percent == null
            ? l10n.updateDownloading(version)
            : '${l10n.updateDownloading(version)} · $percent%',
        null,
        null,
      ),
      UpdateStopped(:final error) => (
        error == AppError.noInternet
            ? l10n.updateStoppedOffline
            : l10n.updateStopped,
        l10n.tryAgain,
        c.tryAgain,
      ),
      UpdateReady(mustAllow: true) => (
        l10n.updateAllow,
        l10n.updateAllowButton,
        c.install,
      ),
      UpdateReady(:final version, :final problem) => (
        switch (problem) {
          InstallResult.noSpace => l10n.updateNoSpace,
          null || InstallResult.cancelled => l10n.updateReady(version),
          InstallResult.failed => l10n.updateNotInstalled,
        },
        l10n.updateNow,
        c.install,
      ),
      UpdateInstalling() => (l10n.updateInstalling, null, null),
    };
    final loading = state is UpdateDownloading || state is UpdateInstalling;
    return Material(
      color: Brand.softBlue,
      shape: const Border(bottom: BorderSide(color: Brand.softBlueLine)),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
              child: Row(
                children: [
                  // The button goes under the text when both don't fit.
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        Semantics(
                          container: true,
                          // Not every percent is read aloud.
                          liveRegion: state is! UpdateDownloading,
                          child: Text(
                            text,
                            style: t.bodyMedium?.copyWith(
                              color: Brand.navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (action != null)
                          FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(64, 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            onPressed: run,
                            child: Text(action),
                          ),
                      ],
                    ),
                  ),
                  // No tooltip: this lies outside the pages.
                  if (state is! UpdateInstalling)
                    IconButton(
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: Icon(
                        Icons.close,
                        size: 20,
                        color: Brand.navy,
                        semanticLabel: state is UpdateDownloading
                            ? l10n.updateCancel
                            : l10n.updateLater,
                      ),
                      onPressed: c.hide,
                    )
                  else
                    const SizedBox(width: 12, height: 48),
                ],
              ),
            ),
            if (loading)
              LinearProgressIndicator(
                minHeight: 5,
                value: switch (state) {
                  UpdateDownloading(:final percent?) => percent / 100,
                  _ => null,
                },
                color: Brand.teal,
                backgroundColor: Brand.softBlueLine,
              ),
          ],
        ),
      ),
    );
  }
}
