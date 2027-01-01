import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../features/quests/logic/quest_provider.dart';
import 'glass_card.dart';
import 'mode_palette.dart';
import 'library_page.dart';
import '../../features/quran/quran_screen.dart';
import '../../features/dhikr/dhikr_sheet.dart';

const tabs = ['Everyday', 'Islamic', 'Impact', 'Active', 'Progress'];
const icons = [
  CupertinoIcons.sun_max_fill,
  CupertinoIcons.moon_stars_fill,
  CupertinoIcons.heart_fill,
  CupertinoIcons.flag_fill,
  CupertinoIcons.chart_bar_fill,
];

class Tabs extends StatefulWidget {
  const Tabs(
    this.index,
    this.select,
    this.count, {
    super.key,
    this.mobile = false,
  });
  final int index, count;
  final ValueChanged<int> select;
  final bool mobile;
  @override
  State<Tabs> createState() => _TabsState();
}

class _TabsState extends State<Tabs> {
  double? drag;
  int get count => widget.count;
  bool get mobile => widget.mobile;

  void move(double dx, double width) {
    final destination = (dx * tabs.length / width - .5).clamp(
      0.0,
      tabs.length - 1.0,
    );
    if ((drag?.round() ?? widget.index) != destination.round()) {
      HapticFeedback.selectionClick();
    }
    setState(() => drag = destination);
  }

  void settle() {
    final chosen = drag?.round();
    setState(() => drag = null);
    if (chosen != null && chosen != widget.index) widget.select(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final focus = drag ?? widget.index.toDouble();
    return SizedBox(
      width: mobile ? double.infinity : 528 * context.scale.clamp(1, 1.4),
      child: Glass(
        padding: const EdgeInsets.all(4),
        opacity: mobile ? .57 : .38,
        child: LayoutBuilder(
          builder: (context, c) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (event) =>
                move(event.localPosition.dx, c.maxWidth),
            onHorizontalDragUpdate: (event) =>
                move(event.localPosition.dx, c.maxWidth),
            onHorizontalDragEnd: (_) => settle(),
            onHorizontalDragCancel: () => setState(() => drag = null),
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedAlign(
                    alignment: Alignment(focus * 2 / (tabs.length - 1) - 1, 0),
                    duration: drag == null
                        ? context.duration(305)
                        : Duration.zero,
                    curve: Curves.easeOutCubic,
                    child: FractionallySizedBox(
                      widthFactor: 1 / tabs.length,
                      heightFactor: 1,
                      child: AnimatedScale(
                        duration: context.duration(160),
                        scale: drag != null && !context.still ? 1.065 : 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: context.dark
                                  ? [
                                      context.colors.primaryContainer,
                                      context.colors.surface,
                                    ]
                                  : [
                                      Colors.white,
                                      context.colors.primaryContainer,
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(36),
                            border: Border.all(
                              color: Colors.white.withValues(
                                alpha: context.dark ? .24 : .94,
                              ),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: context.blue.withValues(alpha: .17),
                                blurRadius: 11,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (int i = 0; i < tabs.length; i++)
                      Expanded(child: item(context, i, focus.round() == i)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget item(BuildContext context, int i, bool active) {
    final neutral = widget.index >= 3;
    final color = active
        ? context.blue
        : neutral
        ? context.muted
        : context.ink;
    final text = Text(
      tabs[i],
      textAlign: TextAlign.center,
      style: type(
        mobile ? 12 : 15,
        color: color,
        weight: active ? 600 : 500,
        spacing: -.25,
      ),
    );
    final symbol = Badge.count(
      count: count,
      isLabelVisible: i == 3 && count > 0,
      backgroundColor: context.blue,
      textColor: context.colors.onPrimary,
      child: AnimatedScale(
        duration: context.duration(270),
        curve: Curves.easeOutBack,
        scale: active && !context.still ? 1.1 : 1,
        child: TweenAnimationBuilder<double>(
          key: ValueKey((active, i == 3 ? count : 0)),
          duration: context.duration(490),
          tween: Tween(
            begin: !context.still && (active || i == 3 && count > 0) ? 0 : 1,
            end: 1,
          ),
          child: Icon(icons[i], size: mobile ? 22 : 17, color: color),
          builder: (_, t, child) {
            final beat = math.sin(math.pi * t);
            final kick = math.sin(2 * math.pi * t) * (1 - t);
            final tilt = switch (i) {
              0 => t * math.pi / 2,
              1 => -.53 * kick,
              3 => .39 * kick,
              _ => 0.0,
            };
            return Transform.translate(
              offset: Offset(0, i == 2 ? 0 : -beat * 3.5),
              child: Transform.rotate(
                angle: tilt,
                child: Transform.scale(
                  scale: i == 2
                      ? 1 + .22 * beat + .09 * math.sin(5 * math.pi * t) * beat
                      : 1 + .11 * beat,
                  child: child,
                ),
              ),
            );
          },
        ),
      ),
    );
    return Semantics(
      selected: active,
      button: true,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(34),
        child: InkWell(
          borderRadius: BorderRadius.circular(34),
          onTap: () {
            if (!active) HapticFeedback.selectionClick();
            widget.select(i);
          },
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: mobile ? 2 : 5,
              vertical: mobile ? 8 : 0,
            ),
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            child: mobile
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      symbol,
                      gap(3),
                      FittedBox(fit: BoxFit.scaleDown, child: text),
                    ],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      symbol,
                      gap(i == 3 && count > 0 ? 16 : 8),
                      Flexible(
                        child: FittedBox(fit: BoxFit.scaleDown, child: text),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class GlobalHeader extends StatelessWidget {
  const GlobalHeader({
    super.key,
    required this.index,
    required this.select,
    required this.data,
    required this.mobile,
    required this.settings,
    required this.commands,
    required this.surprise,
    required this.add,
  });
  final int index;
  final ValueChanged<int> select;
  final QuestState data;
  final bool mobile;
  final VoidCallback settings, add, surprise, commands;
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 700;
    final compactTitle = narrow && context.scale <= 1.2;
    final short =
        compactTitle &&
        MediaQuery.sizeOf(context).height -
                MediaQuery.paddingOf(context).vertical <
            720;
    final tight = width < 1220 || context.scale > 1.0;
    final shortcutLabel =
        [
          TargetPlatform.iOS,
          TargetPlatform.macOS,
        ].contains(Theme.of(context).platform)
        ? '⌘ K'
        : 'Ctrl K';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              flex: mobile ? 3 : 1,
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(mobile ? 10 : 12),
                    child: softImage(
                      'assets/ui/${index == 0 ? data.board.palette.asset : ModePalette.graphite.asset}-mark.webp',
                      height: mobile ? 36 : 42,
                      width: mobile ? 36 : 42,
                    ),
                  ),
                  gap(width < 360 ? 8 : 12),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sidequest',
                            style: type(
                              mobile ? 21 : 25,
                              weight: 600,
                              spacing: -.45,
                              color: context.ink,
                            ),
                          ),
                          if (compactTitle)
                            Text(
                              DateFormat('EEE, MMM d').format(data.today),
                              style: type(12, color: context.ink),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (!mobile)
              Tabs(
                index == 0 ? data.board.index : index + 2,
                select,
                data.activeQuests.length,
              ),
            Expanded(
              flex: mobile ? 0 : 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Glass(
                    child: Tooltip(
                      message: 'Commands ($shortcutLabel)',
                      child: TextButton(
                        onPressed: commands,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 44),
                          padding: EdgeInsets.symmetric(
                            horizontal: tight ? 0 : 11,
                          ),
                          foregroundColor: context.ink,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(CupertinoIcons.search, size: 20),
                            if (!tight) ...[
                              gap(7),
                              Text(shortcutLabel, style: type(13, weight: 600)),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  gap(tight ? 6 : 10),
                  Glass(
                    child: IconButton(
                      tooltip: 'Settings',
                      onPressed: settings,
                      icon: const Icon(CupertinoIcons.gear_alt, size: 23),
                      color: context.ink,
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                    ),
                  ),
                  gap(tight ? 6 : 10),
                  if (tight)
                    Glass(
                      child: IconButton(
                        tooltip: 'New quest',
                        onPressed: add,
                        color: context.ink,
                        icon: const Icon(CupertinoIcons.add, size: 24),
                        constraints: const BoxConstraints.tightFor(
                          width: 44,
                          height: 44,
                        ),
                      ),
                    )
                  else
                    // Secondary: the focused card owns the only filled
                    // action on a board.
                    Glass(
                      child: TextButton.icon(
                        onPressed: add,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          foregroundColor: context.ink,
                        ),
                        icon: const Icon(CupertinoIcons.plus, size: 19),
                        label: Text('New quest', style: type(15, weight: 600)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        gap(
          narrow
              ? 12
              : MediaQuery.sizeOf(context).height < 820
              ? 14
              : 25,
        ),
        if (!compactTitle) ...[
          Text(
            DateFormat('EEEE, MMMM d').format(data.today),
            style: type(
              mobile ? 14 : 17,
              weight: 500,
              spacing: 0,
              color: context.ink,
            ),
          ),
          gap(4),
        ],
        Semantics(
          header: true,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: short
                  ? width * .65
                  : compactTitle
                  ? width * .585
                  : double.infinity,
            ),
            child: AnimatedSwitcher(
              duration: context.duration(275),
              layoutBuilder: (current, old) => Stack(
                alignment: Alignment.centerLeft,
                children: [...old, ?current],
              ),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, .10),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: _WholeWords(
                [
                  data.impact
                      ? 'Make a difference'
                      : data.islamic
                      ? 'Assalamu alaykum'
                      : 'Today’s adventures',
                  'Active quests',
                  'Your progress',
                ][index],
                key: ValueKey((index, data.board)),
                style: type(
                  narrow
                      ? short
                            ? (width * .067).clamp(20.0, 32.0)
                            : (width * .090).clamp(27.0, 39.0)
                      : MediaQuery.sizeOf(context).height < 820
                      ? 46
                      : 58,
                  weight: 700,
                  spacing: narrow ? -.72 : -1.13,
                  height: compactTitle ? 1.055 : 1.1,
                  color: context.ink,
                ).copyWith(fontFamily: 'Manrope'),
              ),
            ),
          ),
        ),
        gap(narrow ? 10 : 14),
        Wrap(
          spacing: narrow ? 10 : 16,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (index == 0 && data.islamic) ...[
              shortcut(
                context,
                'Read Qur’an',
                art('quran', 27, ModePalette.north),
                () => openPage(context, const QuranScreen()),
              ),
              shortcut(
                context,
                'Dhikr counter',
                art('beads', 27, ModePalette.north),
                () => sheet<void>(context, const DhikrSheet()),
              ),
            ],
            if (index == 0 && !data.islamic)
              shortcut(
                context,
                data.impact ? 'Find a cause' : 'Surprise me',
                art(data.impact ? 'olive' : 'chest', 29, data.board.palette),
                surprise,
              ),
            if (index == 2) ...[
              stat(
                context,
                CupertinoIcons.calendar,
                '${data.streak}-day streak',
              ),
              stat(context, CupertinoIcons.star, '${data.totalXp} app XP'),
            ],
          ],
        ),
      ],
    );
  }

  Widget shortcut(
    BuildContext context,
    String label,
    Widget icon,
    VoidCallback callback,
  ) => Glass(
    opacity: .62,
    child: TextButton.icon(
      onPressed: callback,
      style: TextButton.styleFrom(
        padding: EdgeInsets.symmetric(
          horizontal: mobile
              ? (MediaQuery.sizeOf(context).width < 366 ? 7 : 12)
              : 18,
        ),
        minimumSize: const Size(44, 44),
        foregroundColor: context.ink,
      ),
      icon: icon,
      label: Text(label, style: type(mobile ? 14 : 16, weight: 600)),
    ),
  );

  Widget stat(BuildContext context, IconData icon, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: mobile ? 18 : 20, color: context.ink),
      gap(4),
      Flexible(
        child: Text(
          label,
          style: type(
            mobile ? 14 : 16,
            weight: 500,
            color: context.ink,
            spacing: -.15,
          ),
        ),
      ),
    ],
  );
}

/// A display heading that shrinks before it breaks a word. Large text sizes
/// wrap between words, never inside one ("adventure / s").
class _WholeWords extends StatelessWidget {
  const _WholeWords(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      var fitted = style;
      if (box.maxWidth.isFinite) {
        final painter = TextPainter(
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        );
        try {
          final face = DefaultTextStyle.of(context).style.merge(style);
          var widest = 0.0;
          for (final word in text.split(' ')) {
            painter.text = TextSpan(text: word, style: face);
            painter.layout();
            widest = math.max(widest, painter.width);
          }
          if (widest > box.maxWidth) {
            fitted = style.copyWith(
              fontSize: (style.fontSize ?? 16) * box.maxWidth / widest * .98,
            );
          }
        } finally {
          painter.dispose();
        }
      }
      return Text(text, style: fitted);
    },
  );
}
