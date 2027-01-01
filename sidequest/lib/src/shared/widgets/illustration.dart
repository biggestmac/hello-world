import 'package:flutter/material.dart';
import 'mode_palette.dart';

/// A tonal map for built-in illustrations only. The original alpha and
/// luminance detail survive the change from a board to the neutral views.
///
/// Small artwork on dark glass uses a lifted map: its shadows start one stop
/// up the ramp so a 27-point icon keeps its silhouette against the night
/// surface instead of dissolving into it. Large artwork keeps the full depth.
class Illustration extends StatelessWidget {
  const Illustration({
    super.key,
    required this.palette,
    required this.child,
    this.lift = false,
  });
  final ModePalette palette;
  final Widget child;
  final bool lift;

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
  static final _lifted = {
    for (final palette in ModePalette.values)
      palette: _matrix([
        switch (palette) {
          ModePalette.summit => Color.lerp(palette.accent, palette.mid, .35)!,
          _ => Color.lerp(palette.shade, palette.mid, .4)!,
        },
        palette.mid,
        Color.lerp(palette.bright, palette.light, .55)!,
        const Color(0xffffffff),
      ]),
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
    return _matrix(anchors);
  }

  static ColorFilter _matrix(List<Color> anchors) {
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
    colorFilter: lift && Theme.of(context).brightness == Brightness.dark
        ? _lifted[palette]!
        : _inks[palette]!,
    child: ColorFiltered(colorFilter: _bands, child: child),
  );
}
