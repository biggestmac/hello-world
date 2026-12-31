import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'glass_card.dart';
import 'mode_palette.dart';

/// A single pass of light when a landscape opens. Only the sky repaints.
class SkyLight extends StatelessWidget {
  const SkyLight(this.palette, {super.key});
  final ModePalette palette;

  @override
  Widget build(BuildContext context) {
    if (context.still || MediaQuery.highContrastOf(context)) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 2200),
          tween: Tween(begin: 0, end: 1),
          builder: (context, t, _) =>
              CustomPaint(painter: _Light(palette, t, context.dark)),
        ),
      ),
    );
  }
}

class _Light extends CustomPainter {
  const _Light(this.palette, this.t, this.dark);
  final ModePalette palette;
  final double t;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0 || t == 1 || size.isEmpty) return;
    final w = size.width, h = size.height;
    // Match the horizontal crop of the 2:1 illustrations in Scenery.
    final fraction = (w / (2 * h)).clamp(.25, 1.0);
    double x(double u) => w * (.885 + (u - .885) / fraction);
    final pulse = math.pow(math.sin(t * math.pi), 2).toDouble();
    final sweep = Curves.easeInOutCubic.transform(t);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    void glow(Offset center, double radius, Color color, double alpha) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: alpha * pulse),
              color.withValues(alpha: 0),
            ],
          ).createShader(rect),
      );
    }

    switch (palette) {
      case ModePalette.graphite:
        break;
      case ModePalette.north:
        final star = Offset(x(.84), h * .308);
        glow(star, h * .155, palette.light, dark ? .45 : .28);
        for (int i = 0; i < 2; i++) {
          final path = Path();
          for (int j = 0; j <= 48; j++) {
            final u = .48 + j * .013;
            final y =
                .365 +
                .11 * math.sin((u - .76) * 8.6) -
                .1 * math.cos(u * 10) +
                .04 * math.sin(u * 17 - t * 6) +
                i * .065;
            if (j == 0) {
              path.moveTo(x(u), h * y);
            } else {
              path.lineTo(x(u), h * y);
            }
          }
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = h * .047
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * .028)
              ..color = palette.light.withValues(alpha: .38 * pulse),
          );
        }
        canvas.translate(star.dx, star.dy);
        canvas.rotate(.23 * math.sin(t * math.pi * 2));
        for (int i = 0; i < 4; i++) {
          final l = h * (i.isEven ? .098 : .072) * pulse;
          final ray = Path()
            ..moveTo(0, -3)
            ..lineTo(l, 0)
            ..lineTo(0, 3)
            ..close();
          canvas.drawPath(
            ray,
            Paint()..color = Colors.white.withValues(alpha: pulse * .92),
          );
          canvas.rotate(math.pi / 2);
        }
      case ModePalette.summit:
        final peak = Offset(x(.84), h * .245);
        // Let the sun rise behind the mountain, leaving its face in shadow.
        final horizon = Path()
          ..moveTo(0, 0)
          ..lineTo(w, 0)
          ..lineTo(w, h * .52)
          ..lineTo(x(.959), h * .52)
          ..lineTo(peak.dx, peak.dy)
          ..lineTo(x(.721), h * .52)
          ..lineTo(0, h * .52)
          ..close();
        canvas.clipPath(horizon);
        final sun = peak + Offset((sweep - .5) * h * .29, -h * .067 * pulse);
        glow(sun, h * .255, palette.bright, .56);
        glow(sun, h * .135, palette.light, .87);
        glow(sun, h * .062, Colors.white, .94);
        canvas.drawCircle(
          sun,
          h * .021,
          Paint()..color = Colors.white.withValues(alpha: .94 * pulse),
        );
      case ModePalette.violet:
        final u = .71 + .31 * sweep;
        final knot = Offset(x(u), h * (.355 - (u - .836) * 2.6 * .69));
        final axis =
            (Offset(x(.94), h * (.355 - .104 * 2.6 * .69)) -
                    Offset(x(.836), h * .355))
                .direction;
        glow(knot, h * .23, palette.bright, .48);
        canvas.translate(knot.dx, knot.dy);
        canvas.rotate(axis);
        canvas.scale(1, .085);
        glow(Offset.zero, h * .25, Colors.white, .94);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Light old) =>
      t != old.t || dark != old.dark || palette != old.palette;
}
