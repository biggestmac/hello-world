import 'package:sidequest/src/shared/widgets/mode_palette.dart';
import 'artwork.dart' if (dart.library.js_interop) 'artwork_web.dart';
import 'dart:ui' as ui;
import 'illustration.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import '../../features/settings/logic/settings_provider.dart';
import '../../features/quests/data/legacy_catalog.dart';
import 'package:flutter/material.dart';

extension Palette on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  Color get ink => colors.onSurface;
  Color get muted => colors.onSurfaceVariant;
  Color get blue => colors.primary;
  bool get dark => colors.brightness == Brightness.dark;
  Color get wash => blue.withValues(alpha: dark ? 0.18 : .09);
  bool get still => MediaQuery.disableAnimationsOf(this);
  Duration duration(int ms) =>
      still ? Duration.zero : Duration(milliseconds: ms);
  double get scale => MediaQuery.textScalerOf(this).scale(16) / 16;
}

TextStyle type(
  double size, {
  int weight = 500,
  Color? color,
  double spacing = 0,
  double height = 1.25,
}) => TextStyle(
  fontSize: size,
  fontFamily: size >= 22 ? 'Manrope' : 'DMSans',
  fontWeight: FontWeight.values[weight ~/ 100 - 1],
  letterSpacing: size < 16
      ? 0
      : size >= 22
      ? -.02 * size
      : spacing,
  height: height,
  color: color,
  fontFeatures: const [ui.FontFeature.tabularFigures()],
  fontVariations: [ui.FontVariation('wght', weight.toDouble())],
);

class Glass extends ConsumerWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 40,
    this.opacity = .42,
    this.tint,
    this.pageIndex,
    this.blur = true,
    this.padding = EdgeInsets.zero,
  });
  final Widget child;
  final double radius, opacity;
  final bool blur;
  final Color? tint;
  final int? pageIndex;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final round = BorderRadius.circular(radius);
    final content = Padding(padding: padding, child: child);
    final strength = !blur || MediaQuery.highContrastOf(context)
        ? 0.0
        : ref.watch(settingsProvider.select((s) => s.glass));
    final base = tint ?? context.colors.surface;
    if (strength == 0) {
      return ClipRRect(
        borderRadius: round,
        child: DecoratedBox(
          decoration: BoxDecoration(color: base, borderRadius: round),
          child: content,
        ),
      );
    }

    // A moving card never needs a per-frame readback of the backdrop.
    // Keep the tint and rim cached and move only the specular highlight.
    if (pageIndex != null) {
      return _DeckGlass(
        base: base,
        radius: radius,
        strength: strength,
        index: pageIndex!,
        child: content,
      );
    }
    final transparency = (1 - opacity) * (context.dark ? .72 : 1);
    final color = base.withValues(alpha: 1 - strength * transparency);
    final shape = LiquidGlassShape.roundedRectangle(cornerRadius: radius);
    final specular = LiquidGlassLight.specular(
      thickness: 2,
      intensity: .32 + .84 * strength,
    );
    final glow = LiquidGlassLight.glow(thickness: 8, intensity: .52 * strength);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: round,
        boxShadow: [
          BoxShadow(
            blurRadius: 16,
            spreadRadius: tint == null ? -2 : -5,
            offset: const Offset(0, 6),
            color: Colors.black.withValues(alpha: context.dark ? 0.26 : .12),
          ),
          BoxShadow(
            blurRadius: 2,
            offset: const Offset(0, 1),
            color: Colors.black.withValues(alpha: .10),
          ),
        ],
      ),
      child: LiquidGlassLens(
        touch: context.still || tint != null
            ? null
            : const LiquidGlassTouch(flex: LiquidGlassFlex.subtle()),
        style: LiquidGlassStyle(
          shape: shape,
          color: color,
          specular: specular,
          glow: glow,
          blur: 5 + 9 * strength,
          refractionIndex: 1 + .26 * strength,
          refractionWidth: 5 + 8 * strength,
          magnification: 1 + .035 * strength,
          saturation: 1 + .32 * strength,
          liteGlass: !ui.ImageFilter.isShaderFilterSupported,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: round,
            border: Border.all(
              color: Colors.white.withValues(
                alpha: (context.dark ? .18 : .66) * strength,
              ),
            ),
            // A denser base keeps text clear over the shifting landscape.
            gradient: tint == null
                ? null
                : LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(
                        alpha: (context.dark ? .04 : .26) * strength,
                      ),
                      base.withValues(alpha: .04 * strength),
                      base.withValues(alpha: .88 * strength),
                    ],
                    stops: const [0, .26, .74],
                  ),
          ),
          child: content,
        ),
      ),
    );
  }
}

class _DeckGlass extends StatelessWidget {
  const _DeckGlass({
    required this.base,
    required this.radius,
    required this.strength,
    required this.index,
    required this.child,
  });
  final Color base;
  final double radius, strength;
  final int index;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final dark = context.dark;
    final scroll = context.still
        ? null
        : Scrollable.maybeOf(context, axis: Axis.horizontal)?.position;
    final r = BorderRadius.circular(radius);
    final surface = context.colors.surface;
    final violet = dark && base.b > base.r && base.b > base.g;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? .35 : .18),
            offset: const Offset(0, 13),
            blurRadius: 22,
            spreadRadius: -7,
          ),
          BoxShadow(
            color: base.withValues(alpha: .28 * strength),
            offset: const Offset(0, 5),
            blurRadius: 13,
          ),
        ],
      ),
      child: ClipRSuperellipse(
        borderRadius: r,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: const Alignment(.5, 1),
                    colors: [
                      Color.lerp(
                        base,
                        Colors.white,
                        (dark ? .09 : .34) * strength,
                      )!,
                      base.withValues(alpha: 1 - .13 * strength),
                      Color.lerp(base, surface, .64 * strength)!,
                      Color.lerp(base, surface, .93 * strength)!,
                    ],
                    stops: const [0, .37, .69, 1],
                  ),
                ),
              ),
            ),
            if (scroll != null)
              RepaintBoundary(
                child: CustomPaint(
                  painter: _Reflection(scroll, index, radius, strength, dark),
                ),
              ),
            RepaintBoundary(child: child),
            IgnorePointer(
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: RoundedSuperellipseBorder(
                    borderRadius: r,
                    side: BorderSide(
                      color: Colors.white.withValues(
                        alpha:
                            (violet
                                ? .46
                                : dark
                                ? .23
                                : .86) *
                            strength,
                      ),
                      width: 1.6,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reflected light moves across the glass as the card slides past the viewer.
/// Listen at paint time so dragging never relays out a card or its text.
class _Reflection extends CustomPainter {
  _Reflection(this.scroll, this.index, this.radius, this.strength, this.dark)
    : super(repaint: scroll);
  final ScrollPosition? scroll;
  final int index;
  final double radius, strength;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final metrics = scroll;
    var shift = 0.0;
    if (metrics != null &&
        metrics.hasContentDimensions &&
        metrics is PageMetrics) {
      final pages = metrics as PageMetrics;
      shift = ((pages.page ?? 0) - index).clamp(-1.4, 1.4) * .44;
    }
    final rect = Offset.zero & size;
    final bounds = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    Color white(double alpha) =>
        Colors.white.withValues(alpha: alpha * strength);
    final peak = dark ? .105 : .31;
    final reflection = LinearGradient(
      begin: Alignment(-1 + shift * 2, -.85),
      end: Alignment(1 + shift * 2, .35),
      colors: [
        white(peak),
        white(peak * .84),
        white(peak * .32),
        white(0),
        white(0),
        white(peak * .35),
      ],
      stops: const [0, .14, .30, .52, .77, 1],
    );
    canvas.drawRRect(bounds, Paint()..shader = reflection.createShader(rect));
    final rim = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        white(dark ? .48 : .98),
        white(.1),
        white(.05),
        white(dark ? .38 : .84),
      ],
      stops: const [0, .32, .69, 1],
    );
    canvas.drawRRect(
      bounds.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..shader = rim.createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_Reflection old) =>
      scroll != old.scroll ||
      index != old.index ||
      radius != old.radius ||
      strength != old.strength ||
      dark != old.dark;
}

// The original object sheet also supplies the nature and family activities.
Widget _souvenir(int i, double side) {
  const x = [13, 263, 500, 763, 1005, 1266, 1520];
  const y = [38, 275, 507, 755, 1000];
  final row = i ~/ 6, col = i % 6;
  final left = col == 4 && row == 3 ? 1027.0 : x[col].toDouble();
  final right = col == 3 && row == 3 ? 1026.0 : x[col + 1].toDouble();
  final top = y[row].toDouble();
  final bottom = y[row + 1].toDouble();
  return _sprite(
    'assets/ui/quests.webp',
    side,
    Rect.fromLTRB(left, top, right, bottom),
  );
}

// Tiny local mipmaps share the same crop as their high-resolution assets.
// Fade only on a cold decode. A cached sprite paints in its first frame.
Widget softImage(
  String asset, {
  double? width,
  double? height,
  BoxFit? fit,
  Alignment alignment = Alignment.center,
}) {
  final thumbnail = asset.replaceFirst('assets/ui/', 'assets/thumbs/');
  Widget blur() => ImageFiltered(
    imageFilter: ui.ImageFilter.blur(
      sigmaX: width == 1536 ? 15 : 3,
      sigmaY: width == 1536 ? 15 : 3,
      tileMode: TileMode.clamp,
    ),
    child: Image(
      image: artwork(thumbnail),
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      excludeFromSemantics: true,
    ),
  );
  return Image(
    image: artwork(asset),
    width: width,
    height: height,
    fit: fit,
    alignment: alignment,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
    frameBuilder: (context, child, frame, sync) {
      if (sync) return child;
      if (frame == null) return blur();
      if (context.still) return child;
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 220),
        child: child,
        builder: (_, t, full) => t == 1
            ? full!
            : Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(opacity: 1 - t, child: blur()),
                  Opacity(opacity: t, child: full),
                ],
              ),
      );
    },
  );
}

Widget _sprite(String asset, double side, Rect region) {
  // Both sheets use a 1536 × 1024 canvas.
  final w = region.width, h = region.height;
  final left = region.left, top = region.top;
  return SizedBox.square(
    dimension: side,
    child: FittedBox(
      child: ClipRect(
        child: Align(
          alignment: Alignment(
            2 * left / (1536 - w) - 1,
            2 * top / (1024 - h) - 1,
          ),
          widthFactor: w / 1536,
          heightFactor: h / 1024,
          child: softImage(asset, width: 1536, height: 1024),
        ),
      ),
    ),
  );
}

// Icon-sized artwork sits on glass, so it lifts its shadows in dark mode.
Widget art(String name, double size, ModePalette palette) => Illustration(
  palette: palette,
  lift: size <= 60,
  child: _artSprite(name, size),
);

Widget _artSprite(String name, double size) {
  const sheets = {
    'outings': ['instant', 'sundae', 'backpack', 'skates', 'bands', 'chest'],
    'community': [
      'masjid',
      'envelope',
      'olive',
      'groceries',
      'flask',
      'baklava',
    ],
  };
  for (final sheet in sheets.entries) {
    final i = sheet.value.indexOf(name);
    if (i >= 0) {
      return _sprite(
        'assets/ui/${sheet.key}.webp',
        size,
        Rect.fromLTWH((i % 3) * 512.0, (i ~/ 3) * 512.0, 512, 512),
      );
    }
  }
  const objects = ['quran', 'dates', 'beads', 'rug', 'lantern', 'tea'];
  final i = objects.indexOf(name);
  if (i >= 0) {
    // The prayer rug's fringe crosses the grid slightly.
    final rect = switch (name) {
      'rug' => const Rect.fromLTRB(0, 512, 528, 1024),
      'lantern' => const Rect.fromLTRB(528, 512, 1024, 1024),
      _ => Rect.fromLTWH((i % 3) * 512.0, (i ~/ 3) * 512.0, 512, 512),
    };
    return _sprite('assets/ui/faith.webp', size, rect);
  }
  final item = legacyCatalog.indexWhere((entry) => entry.$3 == name);
  return item < 0 ? _artSprite('lantern', size) : _souvenir(item, size);
}

Widget gap(double n) => SizedBox(width: n, height: n);

class ActionPill extends StatelessWidget {
  const ActionPill(
    this.label,
    this.action, {
    super.key,
    this.icon,
    this.accent,
    this.onAccent,
    this.solid = false,
    this.danger = false,
  });
  final String label;
  final VoidCallback? action;
  final IconData? icon;
  final Color? accent, onAccent;
  final bool solid, danger;
  @override
  Widget build(BuildContext context) {
    final color = danger ? context.colors.error : context.blue;
    return TextButton(
      style: TextButton.styleFrom(
        foregroundBuilder: (context, states, child) {
          final down = states.contains(WidgetState.pressed);
          return AnimatedScale(
            scale: down && !context.still ? .91 : 1,
            duration: context.duration(down ? 85 : 310),
            curve: down ? Curves.easeOut : Curves.easeOutBack,
            child: child,
          );
        },
        foregroundColor: solid ? onAccent ?? Colors.white : color,
        backgroundColor: solid
            ? accent ?? context.colors.secondaryContainer
            : color.withValues(alpha: context.dark ? 0.18 : .09),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        visualDensity: VisualDensity.standard,
        minimumSize: const Size(44, 44),
        shape: const StadiumBorder(),
      ),
      onPressed: action,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 19), gap(6)],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: type(15, weight: 600, spacing: -.3),
            ),
          ),
        ],
      ),
    );
  }
}

class UndoNotice extends StatelessWidget {
  const UndoNotice(this.message, this.undo, {super.key, this.label = 'Undo'});
  final String message, label;
  final VoidCallback undo;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Material(
      color: context.dark ? context.colors.surface : context.ink,
      shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        child: Row(
          children: [
            Expanded(
              child: Text(message, style: type(15, color: Colors.white)),
            ),
            TextButton(
              onPressed: undo,
              style: TextButton.styleFrom(
                foregroundColor: context.dark
                    ? context.blue
                    : context.colors.primaryContainer,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    ),
  );
}

void notify(
  BuildContext context,
  String message, {
  String? action,
  VoidCallback? onTap,
}) {
  final width = MediaQuery.sizeOf(context).width;
  final inset = (width - 480) / 2;
  final side = inset < 16 ? 16.0 : inset;
  final mobile = width < 990 || width < context.scale * 1000;
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        persist: MediaQuery.accessibleNavigationOf(context),
        backgroundColor: context.dark ? context.colors.surface : context.ink,
        content: Text(
          message,
          style: type(15, color: Colors.white),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        margin: EdgeInsets.fromLTRB(side, 0, side, mobile ? 104 : 20),
        duration: Duration(seconds: action == 'Undo' ? 6 : 3),
        action: action == null
            ? null
            : SnackBarAction(
                textColor: context.dark
                    ? context.blue
                    : context.colors.primaryContainer,
                label: action,
                onPressed: onTap!,
              ),
      ),
    );
}

Future<T?> sheet<T>(BuildContext context, Widget body) {
  return showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    enableDrag: true,
    showDragHandle: true,
    isDismissible: true,
    isScrollControlled: true,
    sheetAnimationStyle: context.still ? AnimationStyle.noAnimation : null,
    constraints: const BoxConstraints(maxWidth: 500),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: body,
        ),
      ),
    ),
  );
}
