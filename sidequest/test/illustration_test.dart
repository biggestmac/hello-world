import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/src/shared/widgets/illustration.dart';
import 'package:sidequest/src/shared/widgets/mode_palette.dart';

void main() {
  testWidgets('Illustrations preserve detail and alpha using the mode colors', (
    tester,
  ) async {
    final key = GlobalKey();
    for (final palette in ModePalette.values) {
      await tester.pumpWidget(
        Center(
          child: RepaintBoundary(
            key: key,
            child: Illustration(
              palette: palette,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                textDirection: TextDirection.ltr,
                children: [
                  for (final color in const [
                    Colors.transparent,
                    Colors.black,
                    Color(0xff606060),
                    Color(0xffb4b4b4),
                    Colors.white,
                    Color(0x80204020),
                  ])
                    SizedBox.square(
                      dimension: 8,
                      child: ColoredBox(color: color),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage();
        try {
          return (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!.buffer.asUint8List();
        } finally {
          image.dispose();
        }
      });
      int channel(int patch, int component) =>
          bytes![(4 * 48 + 8 * patch + 4) * 4 + component];
      expect(channel(0, 3), 0);
      expect(channel(5, 3), closeTo(128, 1));
      for (int c = 0; c < 3; c++) {
        expect(channel(4, c), greaterThanOrEqualTo(253));
      }
      // A single channel can saturate before white, e.g. red in Summit Glow.
      double brightness(int i) =>
          .26 * channel(i, 0) + .63 * channel(i, 1) + .11 * channel(i, 2);
      for (int i = 1; i < 4; i++) {
        expect(brightness(i + 1) - brightness(i), greaterThan(25));
      }
      final r = channel(3, 0), g = channel(3, 1), b = channel(3, 2);
      switch (palette) {
        case ModePalette.north:
          expect(g, greaterThan(r + 45));
        case ModePalette.violet:
          expect(b, greaterThan(g + 55));
        case ModePalette.summit:
          expect(r, greaterThan(b + 120));
        case ModePalette.graphite:
          expect((b - r).abs(), lessThan(15));
      }
    }
  });
}
