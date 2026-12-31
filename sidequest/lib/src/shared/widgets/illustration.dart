import 'package:flutter/material.dart';
import 'mode_palette.dart';

/// A tonal map for built-in illustrations only. The original alpha and
/// luminance detail survive the change from a board to the neutral views.
class Illustration extends StatelessWidget {
  const Illustration({super.key, required this.palette, required this.child});
  final ModePalette palette;
  final Widget child;

  // Convert RGB to three saturating luminance bands. A single tint would
  // flatten the highlights and make the artwork difficult to read at 27px.
  static final _bands = ColorFilter.matrix([
    for (final (start, width) in const [(0, 92), (92, 88), (180, 75)]) ...[
      .26 * 255 / width,
      .63 * 255 / width,
      .11 * 255 / width,
      0,
      -255.0 * start / width,
    ],
    0,
    0,
    0,
    1,
    0,
  ]);

  static final _inks = {
    for (final palette in ModePalette.values) palette: _ink(palette),
  };

  static ColorFilter _ink(ModePalette p) {
    final anchors = <Color>[
      p.deep,
      switch (p) {
        ModePalette.summit => p.accent,
        ModePalette.north => p.shade,
        ModePalette.violet => Color.lerp(p.shade, p.mid, .47)!,
        ModePalette.graphite => Color.lerp(p.shade, p.mid, .42)!,
      },
      switch (p) {
        ModePalette.summit => Color.lerp(p.bright, p.light, .48)!,
        ModePalette.north => Color.lerp(p.mid, p.bright, .78)!,
        ModePalette.violet => Color.lerp(p.mid, p.bright, .69)!,
        ModePalette.graphite => Color.lerp(p.mid, p.bright, .70)!,
      },
      const Color(0xffffffff),
    ];
    final channels = anchors.map((c) => [c.r, c.g, c.b]).toList();
    return ColorFilter.matrix([
      for (int i = 0; i < 3; i++) ...[
        for (int j = 0; j < 3; j++) channels[j + 1][i] - channels[j][i],
        0,
        255 * channels.first[i],
      ],
      0,
      0,
      0,
      1,
      0,
    ]);
  }

  @override
  Widget build(BuildContext context) => ColorFiltered(
    colorFilter: _inks[palette]!,
    child: ColorFiltered(colorFilter: _bands, child: child),
  );
}
