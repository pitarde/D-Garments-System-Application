import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_bar.dart';
import '../../core/widgets/popups.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/data/models.dart';
import 'catalog_image_store.dart';

/// The View button at the left of a style or operation. It is always there;
/// without an image it opens "No image yet" (Ken, 2026-12-26).
class ViewImageButton extends StatelessWidget {
  const ViewImageButton({super.key, required this.name, required this.path});
  final String name;

  /// Null = no image.
  final String? path;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = path == null ? Brand.muted : Brand.tealInk;
    return Semantics(
      button: true,
      label: l10n.viewImageOf(name),
      onTap: () => showCatalogImage(context, name: name, path: path),
      excludeSemantics: true,
      child: Material(
        color: path == null ? Brand.background : const Color(0xFFE2F3F1),
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showCatalogImage(context, name: name, path: path),
          child: SizedBox(
            width: 62,
            height: 48,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  path == null
                      ? Icons.image_not_supported_outlined
                      : Icons.image_outlined,
                  size: 20,
                  color: color,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: FittedBox(
                    child: Text(
                      l10n.viewImage,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the image over everything; closing it goes back to the same list.
Future<void> showCatalogImage(
  BuildContext context, {
  required String name,
  required String? path,
}) {
  final still = noMotion(context);
  return Navigator.of(context, rootNavigator: true).push<void>(
    PageRouteBuilder<void>(
      fullscreenDialog: true,
      transitionDuration: still
          ? Duration.zero
          : const Duration(milliseconds: 170),
      reverseTransitionDuration: still ? Duration.zero : kExitTime,
      pageBuilder: (_, _, _) => CatalogImagePage(name: name, path: path),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

class CatalogImagePage extends ConsumerStatefulWidget {
  const CatalogImagePage({super.key, required this.name, required this.path});
  final String name;
  final String? path;

  @override
  ConsumerState<CatalogImagePage> createState() => _CatalogImagePageState();
}

class _CatalogImagePageState extends ConsumerState<CatalogImagePage> {
  Uint8List? _bytes;
  AppError? _error;

  @override
  void initState() {
    super.initState();
    if (widget.path != null) _load();
  }

  Future<void> _load({bool again = false}) async {
    if (_error != null) setState(() => _error = null);
    try {
      final bytes = await ref
          .read(catalogImageStoreProvider)
          .read(widget.path!, again: again);
      if (mounted) setState(() => _bytes = bytes);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e is AppException ? e.error : AppError.generic);
    }
  }

  /// The copy on the phone is damaged: get it again.
  void _broken() {
    if (!mounted || _bytes == null) return;
    setState(() {
      _bytes = null;
      _error = AppError.generic;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final bytes = _bytes;
    return Theme(
      data: redesignTheme(Theme.of(context)),
      child: Scaffold(
        backgroundColor: Brand.background,
        appBar: const CloseBar(),
        body: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
                child: Semantics(
                  header: true,
                  child: Text(
                    widget.name,
                    style: t.titleMedium?.copyWith(
                      color: Brand.navy,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: bytes != null
                    ? ZoomableImage(
                        bytes: bytes,
                        label: l10n.imageOf(widget.name),
                        onBroken: _broken,
                      )
                    : Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: _message(l10n, t),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _message(AppLocalizations l10n, TextTheme t) {
    if (widget.path != null && _error == null) {
      return CircularProgressIndicator(semanticsLabel: l10n.imageLoading);
    }
    final none = widget.path == null;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.image_not_supported_outlined,
            size: 56,
            color: Brand.muted,
          ),
          const SizedBox(height: 12),
          Text(
            none
                ? l10n.noImageYet
                : _error == AppError.noInternet
                ? l10n.imageNoInternet
                : l10n.imageFailed,
            textAlign: TextAlign.center,
            style: t.bodyLarge?.copyWith(color: Brand.ink),
          ),
          if (!none) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => _load(again: true),
              child: Text(l10n.tryAgain),
            ),
          ],
        ],
      ),
    );
  }
}

/// Pinch or the buttons zoom, dragging moves, a double tap zooms in and out.
class ZoomableImage extends StatefulWidget {
  const ZoomableImage({
    super.key,
    required this.bytes,
    required this.label,
    required this.onBroken,
  });
  final Uint8List bytes;
  final String label;
  final VoidCallback onBroken;

  static const maxZoom = 6.0;

  @override
  State<ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<ZoomableImage> {
  final _view = TransformationController();
  Size _size = Size.zero;
  Offset _tap = Offset.zero;

  double get _zoom => _view.value.getMaxScaleOnAxis();

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  /// Zooms to [zoom] around [at] (a place on the screen); the image never
  /// leaves its frame.
  void _zoomTo(double zoom, Offset at) {
    final z = zoom.clamp(1.0, ZoomableImage.maxZoom);
    final point = _view.toScene(at);
    _view.value = Matrix4.identity()
      ..translateByDouble(
        (at.dx - point.dx * z).clamp(_size.width * (1 - z), 0.0),
        (at.dy - point.dy * z).clamp(_size.height * (1 - z), 0.0),
        0,
        1,
      )
      ..scaleByDouble(z, z, 1, 1);
  }

  /// The buttons: around the middle of what is on the screen.
  void _zoomBy(double factor) =>
      _zoomTo(_zoom * factor, _size.center(Offset.zero));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              if (_size != c.biggest) {
                // Turned: start again, or the image could lie outside.
                if (_size != Size.zero) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _view.value = Matrix4.identity();
                  });
                }
                _size = c.biggest;
              }
              return GestureDetector(
                onDoubleTapDown: (d) => _tap = d.localPosition,
                onDoubleTap: () => _zoomTo(_zoom > 1.05 ? 1 : 2.5, _tap),
                child: InteractiveViewer(
                  transformationController: _view,
                  minScale: 1,
                  maxScale: ZoomableImage.maxZoom,
                  child: SizedBox.fromSize(
                    size: c.biggest,
                    child: Image.memory(
                      widget.bytes,
                      fit: BoxFit.contain,
                      semanticLabel: widget.label,
                      gaplessPlayback: true,
                      errorBuilder: (_, _, _) {
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => widget.onBroken(),
                        );
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
          child: AnimatedBuilder(
            animation: _view,
            builder: (_, _) {
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.zoomHint,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: Brand.muted),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    tooltip: l10n.zoomOut,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: const Icon(Icons.remove),
                    onPressed: _zoom <= 1.01 ? null : () => _zoomBy(1 / 1.6),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    tooltip: l10n.zoomIn,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: const Icon(Icons.add),
                    onPressed: _zoom >= ZoomableImage.maxZoom - .01
                        ? null
                        : () => _zoomBy(1.6),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
