import 'package:sidequest/src/shared/widgets/mode_palette.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass_card.dart';

/// Only the featured illustration animates. It settles completely at rest.
class QuestArt extends StatelessWidget {
  const QuestArt({
    super.key,
    required this.name,
    required this.focused,
    required this.press,
    required this.hover,
    required this.palette,
    this.pageIndex,
  });
  final int? pageIndex;
  final String name;
  final bool focused, press, hover;
  final ModePalette palette;

  @override
  Widget build(BuildContext context) {
    final still = context.still;
    final index = pageIndex;
    final scroll = still || index == null
        ? null
        : Scrollable.maybeOf(context, axis: Axis.horizontal)?.position;
    return TweenAnimationBuilder<double>(
      duration: context.duration(focused ? 640 : 210),
      tween: Tween(begin: still ? 1 : 0, end: focused || still ? 1 : 0),
      child: RepaintBoundary(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(30, 4, 30, 22),
          child: AnimatedScale(
            scale: still
                ? 1
                : press
                ? .93
                : hover
                ? 1.055
                : 1,
            curve: Curves.easeOutCubic,
            duration: context.duration(170),
            child: Builder(
              builder: (context) {
                final illustration = FittedBox(
                  fit: BoxFit.contain,
                  child: art(name, 245, palette),
                );
                if (scroll == null || index == null) return illustration;
                // The foreground leads the glass by a few points during a swipe.
                return AnimatedBuilder(
                  animation: scroll,
                  child: RepaintBoundary(child: illustration),
                  builder: (context, child) {
                    final offset = scroll.hasContentDimensions
                        ? ((scroll as PageMetrics).page ?? index.toDouble()) -
                              index
                        : 0.0;
                    final travel = math.sin(offset.clamp(-1.0, 1.0) * math.pi);
                    return Transform.translate(
                      offset: Offset(-18 * travel, -7 * travel.abs()),
                      child: Transform.rotate(
                        angle: name == 'quran' ? 0 : -.07 * travel,
                        child: child,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
      builder: (context, t, child) {
        final rise = Curves.easeOutBack.transform((t * 1.35).clamp(0.0, 1.0));
        return Stack(
          alignment: Alignment.center,
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _Trail(t, context.dark, palette)),
            Transform.translate(
              offset: Offset(0, (1 - rise) * 11),
              child: Transform.rotate(
                angle: (name == 'quran' || still) ? 0 : (rise - 1) * .12,
                child: Transform.scale(scale: .86 + .14 * rise, child: child),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Trail extends CustomPainter {
  const _Trail(this.t, this.dark, this.palette);
  final double t;
  final bool dark;
  final ModePalette palette;

  void star(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()..moveTo(c.dx, c.dy - r);
    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2;
      final next = c + Offset.fromDirection(angle, r);
      final control = c + Offset.fromDirection(angle - math.pi / 4, r * .18);
      path.quadraticBezierTo(control.dx, control.dy, next.dx, next.dy);
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (w < 20 || h < 45) return;
    final center = Offset(w * .5, h * .48);
    final radius = math.min(h * .61, w * .44);
    final light = dark
        ? palette.light
        : Color.lerp(palette.light, Colors.white, .78)!;
    final bounds = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            light.withValues(alpha: dark ? .22 : .87),
            light.withValues(alpha: 0),
          ],
        ).createShader(bounds),
    );
    final ground = Rect.fromCenter(
      center: Offset(w / 2, h * .91),
      width: radius * 1.45,
      height: h * .18,
    );
    canvas.save();
    canvas.translate(ground.center.dx, ground.center.dy);
    canvas.scale(1, ground.height / ground.width);
    final shadow = Rect.fromCircle(
      center: Offset.zero,
      radius: ground.width * .5,
    );
    canvas.drawOval(
      shadow,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.black.withValues(alpha: dark ? .48 : .19),
            Colors.black.withValues(alpha: 0),
          ],
        ).createShader(shadow),
    );
    canvas.restore();

    // A dotted switchback links the illustration to the mark on the app icon.
    final line = Paint()
      ..color = Colors.white.withValues(alpha: dark ? .39 : .85);
    final turn = Path()
      ..moveTo(-2, h * .65)
      ..cubicTo(w * .10, h * .78, w * .22, h * .67, w * .18, h * .48)
      ..cubicTo(w * .13, h * .31, w * .055, h * .56, w * .28, h * .57)
      ..cubicTo(w * .56, h * .58, w * .84, h * .54, w * .89, h * .20);
    final metric = turn.computeMetrics().first;
    final end = metric.length;
    for (double d = (t * 21) % 7; d < end; d += 7) {
      final tangent = metric.getTangentForOffset(d);
      if (tangent != null) canvas.drawCircle(tangent.position, 1.25, line);
    }
    final accent = dark ? palette.light : palette.accent.withValues(alpha: .74);
    for (final (i, (x, y, r)) in [
      (.89, .20, 12.0),
      (.13, .23, 8.0),
      (.82, .71, 8.5),
      (.22, .81, 6.0),
      (.83, .10, 4.0),
      (.92, .61, 4.0),
    ].indexed) {
      final pulse = math.sin(math.pi * t) * (1 + math.sin(t * 9 + i)) * .44;
      final pos = Offset(w * x, h * y - pulse * 6);
      star(
        canvas,
        pos,
        r * (.8 + .2 * t + pulse),
        i % 3 == 0 ? accent : Colors.white.withValues(alpha: dark ? .79 : .98),
      );
    }
  }

  @override
  bool shouldRepaint(_Trail old) =>
      old.t != t || old.dark != dark || old.palette != palette;
}
