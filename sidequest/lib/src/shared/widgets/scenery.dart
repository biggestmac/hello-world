import 'sky_light.dart';
import 'package:flutter/material.dart';
import 'glass_card.dart';
import 'mode_palette.dart';

class Scenery extends StatelessWidget {
  const Scenery(this.palette, {super.key});
  final ModePalette palette;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final dark = context.dark;
    final plum = dark && palette == ModePalette.violet;
    final h =
        MediaQuery.paddingOf(context).top +
        (size.width < 700
            ? (size.width * 1.16).clamp(392.0, 530.0)
            : (size.width * .48).clamp(540.0, 790.0));
    final base = dark
        ? palette.deep
        : Color.lerp(palette.light, Colors.white, .79)!;
    return RepaintBoundary(
      child: AnimatedSwitcher(
        duration: context.duration(350),
        switchInCurve: Curves.easeOutCubic,
        layoutBuilder: (current, previous) =>
            Stack(fit: StackFit.expand, children: [...previous, ?current]),
        child: Stack(
          key: ValueKey((palette, dark)),
          fit: StackFit.expand,
          children: [
            if (palette == ModePalette.graphite)
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: dark
                        ? const [Color(0xff24262c), Color(0xff111216)]
                        : const [Color(0xfffafafa), Color(0xffe8eaee)],
                  ),
                ),
              )
            else ...[
              ColoredBox(color: base),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: h,
                child: FittedBox(
                  fit: BoxFit.fill,
                  child: ClipRect(
                    child: Align(
                      alignment: const Alignment(.77, 0),
                      widthFactor: (size.width / (2 * h)).clamp(.25, 1.0),
                      child: softImage(
                        'assets/ui/${palette.scene(dark)}.webp',
                        width: 1920,
                        height: 960,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: h,
                child: SkyLight(palette),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-.85, .28),
                    radius: 1.05,
                    colors: [
                      palette.bright.withValues(
                        alpha: plum
                            ? .065
                            : dark
                            ? .15
                            : .29,
                      ),
                      palette.bright.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(.96, .65),
                    radius: .8,
                    colors: [
                      palette.mid.withValues(
                        alpha: plum
                            ? .16
                            : dark
                            ? .22
                            : .16,
                      ),
                      palette.mid.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
