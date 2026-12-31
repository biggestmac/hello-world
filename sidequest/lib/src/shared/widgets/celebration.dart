import 'dart:math' as math;
import 'package:flutter/material.dart';

// Runs once per completed quest. No perpetual ticker or pointer interception.
class Celebration extends StatelessWidget {
  const Celebration({super.key, required this.onEnd});
  final VoidCallback onEnd;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    duration: const Duration(milliseconds: 820),
    tween: Tween(begin: 0, end: 1),
    onEnd: onEnd,
    builder: (_, t, _) => CustomPaint(painter: _Starburst(t)),
  );
}

class _Starburst extends CustomPainter {
  const _Starburst(this.t);
  final double t;
  static const colors = [
    Color(0xffed9840),
    Color(0xff109577),
    Color(0xff5687ec),
    Color(0xffec697b),
    Color(0xffa880ee),
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width * .5, size.height * .54);
    final paint = Paint()..strokeCap = StrokeCap.round;
    final ease = Curves.easeOutCubic.transform(t);
    for (int i = 0; i < 34; i++) {
      final angle = i * 2.39996;
      final radius =
          math.min(size.width * .49, 290) * (0.5 + (i % 7) / 11) * ease;
      final center =
          origin +
          Offset(
            math.cos(angle) * radius,
            math.sin(angle) * radius + 110 * t * t - 60 * ease,
          );
      paint.color = colors[i % colors.length].withValues(alpha: (1 - t * t));
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle + t * 4);
      if (i % 3 == 0) {
        final star = Path();
        for (int j = 0; j < 8; j++) {
          final point = Offset.fromDirection(
            j * math.pi / 4,
            j.isEven ? 8 : 2.5,
          );
          if (j == 0) {
            star.moveTo(point.dx, point.dy);
          } else {
            star.lineTo(point.dx, point.dy);
          }
        }
        canvas.drawPath(star..close(), paint);
      } else {
        paint.strokeWidth = 4;
        canvas.drawLine(Offset.zero, Offset(0, i.isOdd ? 6 : 1), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Starburst oldDelegate) => t != oldDelegate.t;
}
