import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sidequest/src/shared/widgets/glass_card.dart';
import '../../data/catalog.dart';
import '../../../../shared/widgets/mode_palette.dart';
import '../../data/quest_model.dart';
import 'quest_sheets.dart';
import 'quest_art.dart';
import '../../../../shared/widgets/library_page.dart';
import '../../../quran/quran_screen.dart';
import '../../../dhikr/dhikr_sheet.dart';

class QuestColors {
  const QuestColors(this.day, this.night, this.accent, this.light);
  final Color day, night, accent, light;
  Color ink(BuildContext context) => context.dark ? light : accent;
  Color tint(BuildContext context) => context.dark ? night : day;
}

// Six positions on one ramp per board. Key by catalog slot so swipes,
// invites and Active always show the same tint for a given quest.
final _tones = {
  for (final p in ModePalette.values)
    p: [
      for (final t in const [.38, .12, .54, .02, .46, .25])
        QuestColors(
          Color.lerp(p.light, p.bright, t)!,
          Color.lerp(p.deep, p.mid, .27 + t * .46)!,
          p.accent,
          p.light,
        ),
    ],
};

QuestColors questColors(QuestModel quest) {
  final index = quest.impact
      ? quest.impactSlot
      : quest.islamic
      ? quest.slot
      : quest.daySlot;
  return _tones[quest.board.palette]![index < 0
      ? (quest.together ? 5 : 4)
      : index % 6];
}

String _remaining(QuestModel quest) {
  if (quest.impact) return 'No deadline';
  final left = quest.expiryTime!.difference(DateTime.now());
  if (left.inHours > 0) return '${left.inHours}h ${left.inMinutes % 60}m left';
  if (left.inMinutes > 0) return '${left.inMinutes} min left';
  return 'Under a minute left';
}

Future<void> showQuestDetails(
  BuildContext context,
  QuestModel q, {
  required VoidCallback onAction,
  required VoidCallback onInvite,
  VoidCallback? onLeave,
  bool surprise = false,
}) async {
  HapticFeedback.selectionClick();
  final root = context;
  final colors = questColors(q);
  final action = await sheet<VoidCallback>(
    context,
    Builder(
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetTitle('Quest details'),
          Center(
            child: surprise && !context.still
                ? _Reveal(q.art, q.illustrationPalette)
                : art(q.art, 148, q.illustrationPalette),
          ),
          gap(16),
          Text(q.title, textAlign: TextAlign.center, style: _title(context)),
          if (q.description.isNotEmpty) ...[
            gap(8),
            Text(
              q.description,
              textAlign: TextAlign.center,
              style: type(16, height: 1.45, color: context.ink),
            ),
          ],
          gap(16),
          Text(
            '${q.group}  ·  ${q.topic}  ·  ${q.isActive || q.impact ? _remaining(q) : "24 hours to finish"}',
            textAlign: TextAlign.center,
            style: type(14, color: colors.ink(context), weight: 600),
          ),
          gap(8),
          Text(
            q.impact
                ? 'Finish with a private photo and reflection.'
                : 'A private photo is required to finish.',
            textAlign: TextAlign.center,
            style: type(14, color: context.muted),
          ),
          gap(20),
          // Skiper3's play capsule, expanding from its center on sheet open.
          TweenAnimationBuilder<double>(
            duration: context.duration(280),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: context.still ? 1.0 : 0.0, end: 1.0),
            builder: (context, t, child) => Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: Align(widthFactor: .14 + .86 * t, child: child),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: _primary(
                context,
                q,
                () => Navigator.pop(context, onAction),
              ),
            ),
          ),
          gap(8),
          ActionPill(
            'Invite a friend',
            () => Navigator.pop(context, onInvite),
            icon: CupertinoIcons.person_badge_plus,
          ),
          if (q.topic == 'Qur’an' || q.topic == 'Dhikr') ...[
            gap(8),
            ActionPill(
              q.topic == 'Qur’an' ? 'Read Qur’an' : 'Dhikr counter',
              () => Navigator.pop(context, () {
                if (q.topic == 'Qur’an') {
                  openPage(root, const QuranScreen());
                } else {
                  sheet<void>(root, const DhikrSheet());
                }
              }),
              icon: q.topic == 'Qur’an'
                  ? CupertinoIcons.book
                  : CupertinoIcons.circle_grid_hex,
            ),
          ],
          if (q.isActive)
            TextButton(
              onPressed: () => Navigator.pop(context, onLeave),
              child: const Text('Leave quest'),
            ),
        ],
      ),
    ),
  );
  if (context.mounted) action?.call();
}

Widget _primary(
  BuildContext context,
  QuestModel quest,
  VoidCallback onPressed,
) => ActionPill(
  quest.isActive
      ? 'Add photo'
      : quest.impact
      ? 'Plan quest'
      : 'Start quest',
  onPressed,
  icon: context.scale > 1.3
      ? null
      : quest.isActive
      ? CupertinoIcons.camera_fill
      : CupertinoIcons.play_fill,
  onAccent: quest.isActive && context.dark ? ModePalette.graphite.deep : null,
  accent: quest.isActive
      ? (context.dark
            ? ModePalette.graphite.light
            : ModePalette.graphite.accent)
      : questColors(quest).accent,
  solid: true,
);

TextStyle _title(BuildContext context) => type(
  25,
  weight: 700,
  spacing: -.5,
  color: context.ink,
  height: 1.18,
).copyWith(fontFamily: 'Manrope');

class QuestCard extends StatefulWidget {
  const QuestCard({
    super.key,
    required this.quest,
    required this.index,
    required this.featured,
    required this.onAction,
    required this.onInvite,
    required this.onLeave,
  });
  final int index;
  final bool featured;
  final QuestModel quest;
  final VoidCallback onAction, onInvite, onLeave;
  @override
  State<QuestCard> createState() => _QuestCardState();
}

class _QuestCardState extends State<QuestCard> {
  bool hover = false, pressed = false;
  QuestModel get quest => widget.quest;

  @override
  Widget build(BuildContext context) {
    final palette = questColors(quest);
    final color = quest.isActive ? context.ink : palette.ink(context);
    final screen = MediaQuery.sizeOf(context);
    final short =
        screen.width < 600 &&
        screen.height - MediaQuery.paddingOf(context).vertical < 766;
    final compact = screen.width < 375 || short;
    final inset = short
        ? 12.0
        : compact
        ? 14.0
        : 18.0;
    final meta = type(
      14,
      color: Color.lerp(color, context.ink, .53),
      weight: 600,
    );
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final tint = quest.isActive
        ? (context.dark ? const Color(0xff36383f) : const Color(0xffe0e2e6))
        : palette.tint(context);
    final paper = Color.lerp(
      tint,
      (quest.isActive ? ModePalette.graphite : quest.board.palette).paper(
        context.dark,
      ),
      context.dark ? .77 : .85,
    )!;
    return Glass(
      radius: 34,
      tint: tint,
      pageIndex: widget.index,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Semantics(
              button: true,
              hint: 'Open quest details',
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(34),
                  onTap: () => showQuestDetails(
                    context,
                    quest,
                    onAction: widget.onAction,
                    onInvite: widget.onInvite,
                    onLeave: widget.onLeave,
                  ),
                  hoverColor: Colors.transparent,
                  focusColor: color.withValues(alpha: .14),
                  highlightColor: Colors.transparent,
                  onHover: (v) => setState(() => hover = v),
                  onHighlightChanged: (v) => setState(() => pressed = v),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          inset,
                          inset - 2,
                          inset,
                          0,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              quest.together
                                  ? CupertinoIcons.person_2_fill
                                  : CupertinoIcons.person_fill,
                              color: meta.color,
                              size: 17,
                            ),
                            gap(5),
                            Expanded(
                              child: Text(
                                quest.group,
                                style: meta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                quest.topic,
                                textAlign: TextAlign.right,
                                style: quest.isActive
                                    ? meta.copyWith(color: palette.ink(context))
                                    : meta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: QuestArt(
                          name: quest.art,
                          pageIndex: widget.index,
                          focused: widget.featured,
                          press: pressed,
                          hover: hover,
                          palette: quest.illustrationPalette,
                        ),
                      ),
                      CustomPaint(
                        painter: _FrostLine(paper),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            inset,
                            short ? 3 : 7,
                            inset,
                            short ? 10 : 16,
                          ),
                          child: Column(
                            children: [
                              _BalancedTitle(
                                quest.title,
                                style: _title(context).copyWith(
                                  fontSize: wide
                                      ? 30
                                      : compact
                                      ? 24
                                      : 27,
                                ),
                              ),
                              if (quest.description.isNotEmpty) ...[
                                gap(7),
                                Text(
                                  quest.description,
                                  textAlign: TextAlign.center,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: type(
                                    short
                                        ? 14
                                        : compact
                                        ? 15
                                        : 16,
                                    height: 1.42,
                                    weight: 400,
                                    color: context.ink,
                                  ),
                                ),
                              ],
                              if (quest.isActive) ...[
                                gap(9),
                                Text(
                                  _remaining(quest),
                                  style: type(
                                    14,
                                    color: context.muted,
                                    weight: 600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ColoredBox(
            color: paper,
            child: Padding(
              padding: EdgeInsets.fromLTRB(inset, 0, inset, inset),
              child: !widget.featured
                  ? SizedBox(
                      height: 48,
                      child: Center(
                        child: Text(
                          'View quest',
                          style: type(17, color: color, weight: 600),
                        ),
                      ),
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: _primary(context, quest, widget.onAction),
                        ),
                        gap(8),
                        IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: color.withValues(alpha: .12),
                            foregroundColor: color,
                            minimumSize: const Size(48, 48),
                          ),
                          tooltip: 'Invite a friend',
                          onPressed: widget.onInvite,
                          icon: const Icon(
                            CupertinoIcons.person_badge_plus,
                            size: 22,
                          ),
                        ),
                        if (quest.isActive)
                          IconButton(
                            tooltip: 'Leave quest',
                            onPressed: widget.onLeave,
                            color: color,
                            icon: const Icon(CupertinoIcons.ellipsis),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A continuous, slightly curved edge joins the art and reading surface.
class _FrostLine extends CustomPainter {
  const _FrostLine(this.paper);
  final Color paper;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final wave = Path()
      ..moveTo(0, -24)
      ..cubicTo(w * .25, 5, w * .65, -37, w, -16);
    canvas.drawPath(
      wave,
      Paint()
        ..color = Colors.white.withValues(alpha: .42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    wave
      ..lineTo(w, size.height + 1)
      ..lineTo(0, size.height + 1)
      ..close();
    canvas.drawPath(wave, Paint()..color = paper);
  }

  @override
  bool shouldRepaint(_FrostLine old) => paper != old.paper;
}

// The chest gives way to the actual prize while the sheet opens.
// Content remains actionable throughout the animation.
class _Reveal extends StatelessWidget {
  const _Reveal(this.artwork, this.palette);
  final ModePalette palette;
  final String artwork;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    duration: const Duration(milliseconds: 590),
    tween: Tween(begin: 0, end: 1),
    child: art(artwork, 148, palette),
    builder: (_, t, child) {
      final p = Curves.easeOutBack.transform(((t - .34) / .66).clamp(0.0, 1.0));
      return SizedBox.square(
        dimension: 148,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (t < .50)
              Transform.rotate(
                angle: .13 * math.sin(t * 33),
                child: Transform.scale(
                  scale: (1 - (t - .34) * 6).clamp(0.0, 1.0),
                  child: art('chest', 120, palette),
                ),
              ),
            Transform.scale(
              scale: p,
              child: Transform.rotate(angle: (1 - p) * -.32, child: child),
            ),
          ],
        ),
      );
    },
  );
}

// Try all possible word boundaries when a title takes two lines. Retain the
// original string for selection, screen readers and accessibility scaling.
class _BalancedTitle extends StatelessWidget {
  const _BalancedTitle(this.title, {required this.style});
  final String title;
  final TextStyle style;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final words = title.trim().split(RegExp(r'\s+'));
      final text = Text(
        title,
        style: style,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
      if (words.length < 3) return text;
      final measure = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      );
      final face = DefaultTextStyle.of(context).style.merge(style);
      double width(String value) {
        measure.text = TextSpan(text: value, style: face);
        measure.layout();
        return measure.width;
      }

      try {
        if (width(title) <= box.maxWidth) return text;
        var best = box.maxWidth;
        for (var i = 1; i < words.length - 1; i++) {
          final left = width(words.take(i).join(' '));
          final right = width(words.skip(i).join(' '));
          final proposed = math.max(left, right).ceilToDouble();
          if (proposed < best &&
              width(words.take(i + 1).join(' ')) > proposed) {
            best = proposed;
          }
        }
        return SizedBox(width: best, child: text);
      } finally {
        measure.dispose();
      }
    },
  );
}
