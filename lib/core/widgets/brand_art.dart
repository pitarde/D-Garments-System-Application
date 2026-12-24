import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// The logo mark with "Dina's Garments" under it, on any background.
class BrandLockup extends StatelessWidget {
  const BrandLockup({
    super.key,
    required this.markHeight,
    required this.nameWidth,
    required this.gap,
  });
  final double markHeight, nameWidth, gap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: "Dina's Garments",
    image: true,
    excludeSemantics: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/images/logo_mark.png', height: markHeight),
        SizedBox(height: gap),
        Image.asset('assets/images/logo_name.png', width: nameWidth),
      ],
    ),
  );
}

/// Dark status-bar icons, for the cream screens without an app bar.
class DarkStatusIcons extends StatelessWidget {
  const DarkStatusIcons({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: Colors.transparent,
    ),
    child: child,
  );
}

/// Drawing helpers for the fabric artwork of the 2026-12-22 redesign (GPT's
/// previews in `ChatGPT notes/Redesign UI's`). Sizes are the previews' own.
abstract final class FabricArt {
  static void _rotated(
    Canvas canvas,
    Rect rect,
    double degrees,
    void Function(Rect local) draw,
  ) {
    canvas.save();
    canvas.translate(rect.center.dx, rect.center.dy);
    canvas.rotate(degrees * math.pi / 180);
    draw(
      Rect.fromCenter(
        center: Offset.zero,
        width: rect.width,
        height: rect.height,
      ),
    );
    canvas.restore();
  }

  static void dashed(Canvas canvas, Path path, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 6) {
        canvas.drawPath(m.extractPath(d, math.min(d + 3.5, m.length)), paint);
      }
    }
  }

  static void ring(Canvas canvas, Rect rect, double degrees, Color color) =>
      _rotated(
        canvas,
        rect,
        degrees,
        (r) => dashed(canvas, Path()..addOval(r), color),
      );

  /// A piece of cloth: striped (navy) or checked (teal), with a stitched edge.
  static void swatch(
    Canvas canvas,
    Rect rect,
    double degrees, {
    required Color color,
    required Color line,
    required double spacing,
    required double stitchInset,
    bool checked = false,
  }) => _rotated(canvas, rect, degrees, (r) {
    final shape = RRect.fromRectAndCorners(
      r,
      topLeft: const Radius.circular(12),
      topRight: const Radius.circular(12),
      bottomLeft: const Radius.circular(5),
      bottomRight: const Radius.circular(5),
    );
    _shadow(canvas, shape, 7);
    canvas.drawRRect(shape, Paint()..color = color);
    canvas.save();
    canvas.clipRRect(shape);
    final p = Paint()
      ..color = line
      ..strokeWidth = 1;
    for (var y = r.bottom - spacing; y > r.top; y -= spacing) {
      canvas.drawLine(Offset(r.left, y), Offset(r.right, y), p);
    }
    if (checked) {
      p.color = const Color(0x33FFFFFF);
      for (var x = r.left + spacing; x < r.right; x += spacing) {
        canvas.drawLine(Offset(x, r.top), Offset(x, r.bottom), p);
      }
    }
    canvas.restore();
    dashed(
      canvas,
      Path()..addRRect(
        RRect.fromRectAndRadius(
          r.deflate(stitchInset),
          const Radius.circular(6),
        ),
      ),
      const Color(0xA1FFFFFF),
    );
  });

  static void spool(Canvas canvas, Rect rect, double degrees, double cap) =>
      _rotated(canvas, rect, degrees, (r) {
        final shape = RRect.fromRectAndRadius(r, Radius.circular(cap + 1));
        _shadow(canvas, shape, 4);
        canvas.save();
        canvas.clipRRect(shape);
        canvas.drawRect(r, Paint()..color = Brand.gold);
        final thread = Paint()
          ..color = const Color(0xFFC4892E)
          ..strokeWidth = 1;
        final slope = r.width * math.tan(8 * math.pi / 180);
        for (var y = r.top; y < r.bottom + slope; y += 5) {
          canvas.drawLine(
            Offset(r.left, y),
            Offset(r.right, y - slope),
            thread,
          );
        }
        canvas.drawRect(
          Rect.fromLTWH(r.left, r.top, r.width, cap),
          Paint()..color = const Color(0xFFF2D6A2),
        );
        canvas.drawRect(
          Rect.fromLTWH(r.left, r.bottom - cap, r.width, cap),
          Paint()..color = const Color(0xFFB77923),
        );
        canvas.restore();
      });

  static void _shadow(Canvas canvas, RRect shape, double blur) =>
      canvas.drawRRect(
        shape.shift(const Offset(0, 3)),
        Paint()
          ..color = const Color(0x24123B5D)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
      );

  /// Soft rounded shape behind the first-launch artwork.
  static void wash(Canvas canvas, Rect rect, double degrees, Color color) =>
      _rotated(canvas, rect, degrees, (r) {
        Radius e(double x, double y) =>
            Radius.elliptical(r.width * x, r.height * y);
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            r,
            topLeft: e(.49, .32),
            topRight: e(.51, .58),
            bottomRight: e(.61, .42),
            bottomLeft: e(.39, .68),
          ),
          Paint()..color = color,
        );
      });
}

/// The cream header artwork of Log in, Sign up and Reset password. Drawn from
/// the bottom corners, and smaller on narrow or low headers so the fabric
/// stays clear of the name.
class HeroArtPainter extends CustomPainter {
  const HeroArtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Brand.cream);
    final s = [1.0, size.width / 392, size.height / 220].reduce(math.min);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width, -22 * s),
        width: 260 * s,
        height: 158 * s,
      ),
      Paint()..color = const Color(0x85FFFFFF),
    );

    // Bottom-left corner: y counts up from the bottom edge.
    canvas.save();
    canvas.translate(0, size.height);
    canvas.scale(s);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(16, 18), width: 280, height: 184),
      Paint()..color = const Color(0xFFF1E8D3),
    );
    FabricArt.ring(
      canvas,
      const Rect.fromLTWH(-40, -108, 134, 80),
      -36,
      const Color(0x93B8904B),
    );
    canvas.restore();

    // Bottom-right corner.
    canvas.save();
    canvas.translate(size.width, size.height);
    canvas.scale(s);
    canvas.save();
    canvas.translate(-49.5, -100.5);
    canvas.rotate(-31 * math.pi / 180);
    FabricArt.dashed(
      canvas,
      Path()..addArc(
        Rect.fromCenter(center: Offset.zero, width: 75, height: 35),
        .3,
        math.pi - .6,
      ),
      const Color(0xA0168C88),
    );
    canvas.restore();
    FabricArt.swatch(
      canvas,
      const Rect.fromLTWH(-125, -74, 131, 105),
      17,
      color: Brand.navy,
      line: const Color(0xFF224968),
      spacing: 10,
      stitchInset: 9,
    );
    FabricArt.swatch(
      canvas,
      const Rect.fromLTWH(-101, -55, 131, 105),
      -26,
      color: Brand.teal,
      line: const Color(0x38FFFFFF),
      spacing: 12,
      stitchInset: 9,
      checked: true,
    );
    FabricArt.spool(canvas, const Rect.fromLTWH(-151, -57, 32, 50), 32, 5);
    canvas.restore();
  }

  @override
  bool shouldRepaint(HeroArtPainter oldDelegate) => false;
}

/// Two swatches and a thread spool, 246 x 198 (first-launch corners).
class FabricClusterPainter extends CustomPainter {
  const FabricClusterPainter();
  static const size = Size(246, 198);

  @override
  void paint(Canvas canvas, Size size) {
    FabricArt.swatch(
      canvas,
      const Rect.fromLTWH(75, 17, 141, 144),
      19,
      color: Brand.navy,
      line: const Color(0xFF315672),
      spacing: 11,
      stitchInset: 10,
    );
    FabricArt.swatch(
      canvas,
      const Rect.fromLTWH(103, 46, 141, 144),
      -21,
      color: Brand.teal,
      line: const Color(0xFF73B8AE),
      spacing: 14,
      stitchInset: 10,
      checked: true,
    );
    FabricArt.spool(canvas, const Rect.fromLTWH(18, 58, 48, 72), -29, 7);
  }

  @override
  bool shouldRepaint(FabricClusterPainter oldDelegate) => false;
}
