import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sidequest/src/shared/widgets/glass_card.dart';
import '../../data/quest_model.dart';
import 'quest_card.dart';
import '../../../../shared/widgets/mode_palette.dart';

class BoardTools extends StatelessWidget {
  const BoardTools(this.filter, this.select, this.shuffle, {super.key});
  final int filter;
  final ValueChanged<int> select;
  final VoidCallback? shuffle;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final compact = c.maxWidth / context.scale < 480;
      final label = shuffle == null ? 'Shuffled' : 'Shuffle';
      final icon = Icon(
        shuffle == null ? CupertinoIcons.clock : CupertinoIcons.shuffle,
        size: 20,
      );
      return Wrap(
        alignment: WrapAlignment.spaceBetween,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            spacing: compact ? 4 : 16,
            children: [
              for (final (i, text) in ['All', 'Solo', 'Together'].indexed)
                Semantics(
                  selected: i == filter,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 8 : 12,
                      ),
                      foregroundColor: i == filter ? context.blue : context.ink,
                    ),
                    onPressed: () => select(i),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        gap(8),
                        Text(text, style: type(compact ? 15 : 16, weight: 600)),
                        gap(5),
                        AnimatedContainer(
                          duration: context.duration(160),
                          width: i == filter ? 24 : 0,
                          height: 3,
                          decoration: BoxDecoration(
                            color: context.blue,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          Glass(
            child: c.maxWidth / context.scale < 328
                ? IconButton(
                    tooltip: label,
                    onPressed: shuffle,
                    icon: icon,
                    color: context.ink,
                  )
                : TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      foregroundColor: context.ink,
                      minimumSize: const Size(44, 44),
                    ),
                    onPressed: shuffle,
                    icon: icon,
                    label: Text(label, style: type(15, weight: 600)),
                  ),
          ),
        ],
      );
    },
  );
}

class QuestDeck extends StatelessWidget {
  const QuestDeck({
    super.key,
    required this.items,
    this.visible = true,
    required this.onAction,
    required this.onInvite,
    required this.onLeave,
    required this.browse,
    required this.remaining,
  });
  final bool visible;
  final List<QuestModel> items;
  final int remaining;
  final VoidCallback? browse;
  final ValueChanged<QuestModel> onAction, onInvite, onLeave;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, c) {
      final width = c.crossAxisExtent;
      final span = math.min(width, 1190.0);
      final many = items.length > 1;
      // Keep a focused card at the center at every breakpoint. Extra space
      // reveals neighboring choices instead of enlarging text and illustrations.
      final fraction = !many
          ? 1.0
          : width < 540
          ? (width < 360 || context.scale > 1.25 ? .84 : .78)
          : (410 * context.scale.clamp(1.0, 1.32) / span).clamp(.35, .76);
      return SliverToBoxAdapter(
        child: Center(
          child: SizedBox(
            width: many ? span : math.min(width - 18, 438),
            child: _Pages(
              key: ValueKey(fraction),
              deck: this,
              fraction: fraction,
            ),
          ),
        ),
      );
    },
  );
}

class _Snap extends PageScrollPhysics {
  const _Snap({super.parent});
  @override
  _Snap applyTo(ScrollPhysics? ancestor) =>
      _Snap(parent: buildParent(ancestor));
  @override
  SpringDescription get spring =>
      const SpringDescription(mass: 1, stiffness: 356, damping: 36);
  // No motion threshold: a threshold eases in from zero once broken, which
  // drops the first ~20 points of every drag and leaves the card behind the
  // finger. Direct manipulation moves 1:1 from the first frame.
  @override
  double? get dragStartDistanceMotionThreshold => null;
}

class _Pages extends StatefulWidget {
  const _Pages({super.key, required this.deck, required this.fraction});
  final QuestDeck deck;
  final double fraction;
  @override
  State<_Pages> createState() => _PagesState();
}

class _PagesState extends State<_Pages> with SingleTickerProviderStateMixin {
  late final entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 570),
    value: 1,
  );
  bool? reduced;
  void reveal() {
    if (widget.deck.visible && reduced == false) {
      entrance.forward(from: 0);
    } else {
      entrance.value = 1;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = context.still;
    if (reduced != still) {
      final first = reduced == null;
      reduced = still;
      if (first || still) reveal();
    }
  }

  int get count => widget.deck.items.length;
  // The first card has a neighbor on both sides. Logical indices stay
  // independent of the physical page as the user starts and removes quests.
  late int origin = count > 1 ? 1200 : 0;
  late int page = origin;
  late final controller = PageController(
    viewportFraction: widget.fraction,
    initialPage: origin,
    keepPage: false,
  );
  int slot(int i) => (i - origin) % count;

  // The card nearest the center right now. The indicator follows it live so it
  // always names the card the deck will settle on, while [page] changes only
  // once the motion ends and owns the actions.
  int get live =>
      controller.hasClients && controller.position.hasContentDimensions
      ? (controller.page ?? page.toDouble()).round()
      : page;

  void settle() {
    final now = live;
    if (now != page && mounted) setState(() => page = now);
  }

  @override
  void dispose() {
    entrance.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(_Pages oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.deck.items.length;
    if (widget.deck.visible != oldWidget.deck.visible ||
        widget.deck.items.first.id != oldWidget.deck.items.first.id ||
        count != before) {
      reveal();
    }
    if (count == before) return;
    final oldSlot = (page - origin) % before;
    origin = page - (count > before ? 0 : math.min(oldSlot, count - 1));
  }

  void go(int target) {
    if (!controller.hasClients || count == 1 || target < 0) return;
    HapticFeedback.selectionClick();
    if (context.still) {
      controller.jumpToPage(target);
    } else {
      controller.animateToPage(
        target,
        duration: const Duration(milliseconds: 355),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final deck = widget.deck;
    final scale = context.scale;
    final screen = MediaQuery.sizeOf(context);
    final usable = screen.height - MediaQuery.paddingOf(context).vertical;
    final phone = screen.width < 600;
    final topTabs = screen.width >= 990 && screen.width >= scale * 1000;
    final base = phone
        ? (usable -
                  (usable < 720
                      ? 364
                      : usable < 766
                      ? 399
                      : 425))
              .clamp(308.0, 504.0)
        : topTabs
        ? (usable - (usable < 820 ? 373 : 398)).clamp(404.0, 524.0)
        : (usable - 478).clamp(396.0, 506.0);
    inset = EdgeInsets.fromLTRB(phone ? 6 : 8, 12, phone ? 6 : 8, 20);
    final height =
        base +
        math.max(0, scale - 1) * 265 +
        (deck.items.first.isActive ? 34 : 0);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => go(live - 1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            go(live + 1),
      },
      child: Focus(
        autofocus: true,
        skipTraversal: true,
        child: Column(
          children: [
            SizedBox(
              height: height + 32,
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: PointerDeviceKind.values.toSet(),
                  scrollbars: false,
                ),
                child: NotificationListener<ScrollNotification>(
                  onNotification: (event) {
                    if (event.depth != 0) return false;
                    if (event is ScrollStartNotification &&
                        entrance.isAnimating) {
                      entrance.value = 1;
                    }
                    if (event is ScrollEndNotification) settle();
                    return false;
                  },
                  child: PageView.builder(
                    controller: controller,
                    pageSnapping: false,
                    // Count the slop as part of the drag so the card stays
                    // under the finger from the first frame.
                    dragStartBehavior: DragStartBehavior.down,
                    physics: count == 1
                        ? const NeverScrollableScrollPhysics()
                        : const _Snap(),
                    itemCount: count == 1 ? 1 : null,
                    onPageChanged: (_) {
                      // Only announce the live position here; the settled
                      // page changes when the scroll ends.
                      if (!controller.position.isScrollingNotifier.value) {
                        settle();
                      }
                    },
                    itemBuilder: (context, i) {
                      final q = deck.items[slot(i)];
                      final active = page == i;
                      final card = RepaintBoundary(
                        child: QuestCard(
                          key: ValueKey(q.id),
                          index: i,
                          featured: active,
                          quest: q,
                          onAction: () => deck.onAction(q),
                          onInvite: () => deck.onInvite(q),
                          onLeave: () => deck.onLeave(q),
                        ),
                      );
                      final layer = Padding(
                        padding: inset,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ExcludeFocus(
                              excluding: !active,
                              child: ExcludeSemantics(
                                excluding: !active,
                                child: IgnorePointer(
                                  ignoring: !active,
                                  child: card,
                                ),
                              ),
                            ),
                            if (!active)
                              Semantics(
                                label: 'Show ${q.title}',
                                button: true,
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => go(i),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );

                      final still = context.still;
                      return AnimatedBuilder(
                        animation: Listenable.merge([controller, entrance]),
                        child: layer,
                        builder: (context, child) {
                          final position =
                              controller.hasClients &&
                                  controller.position.hasContentDimensions
                              ? controller.page ?? page.toDouble()
                              : page.toDouble();
                          final delta = (i - position).clamp(-1.0, 1.0);
                          final depth = Curves.easeInOut.transform(delta.abs());
                          final direction = delta.sign;
                          final lag = depth * .16;
                          final arrival = still
                              ? 1.0
                              : Interval(
                                  lag,
                                  1,
                                  curve: Curves.easeOutBack,
                                ).transform(entrance.value);
                          final lift = 1 - arrival;
                          final scale =
                              (1 - depth * (phone ? .1 : .16)) *
                              (1 - .09 * lift);
                          final width =
                              controller.hasClients &&
                                  controller.position.hasViewportDimension
                              ? controller.position.viewportDimension *
                                    widget.fraction
                              : 0.0;
                          // Compensate for the inset from scaling so previews remain
                          // visible even on the smallest supported handsets.
                          // The pull grows with depth, so the card under the
                          // finger keeps pace with it near the center.
                          return Transform.translate(
                            offset: Offset(
                              -direction * width * (1 - scale) * .46 * depth,
                              depth * (phone ? 5 : 10) +
                                  lift * (32 + depth * 24),
                            ),
                            child: Transform.rotate(
                              angle: still
                                  ? 0
                                  : direction *
                                        depth *
                                        ((phone ? .036 : .056) + lift * .13),
                              child: Transform.scale(
                                scale: scale,
                                child: depth < .01
                                    ? child
                                    : Stack(
                                        fit: StackFit.expand,
                                        children: [child!, veil(depth)],
                                      ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
            if (count > 1 || deck.browse != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: phone ? 6 : 20,
                  children: [
                    if (count > 1)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          arrow(false),
                          // Rebuild with the scroll so the indicator always
                          // agrees with the card that is, or will be, centered.
                          AnimatedBuilder(
                            animation: controller,
                            builder: (context, _) {
                              final now = slot(live);
                              return Semantics(
                                label: 'Quest cards',
                                value: '${now + 1} of $count',
                                increasedValue:
                                    '${slot(live + 1) + 1} of $count',
                                decreasedValue:
                                    '${slot(live - 1) + 1} of $count',
                                onIncrease: () => go(live + 1),
                                onDecrease: () => go(live - 1),
                                liveRegion: true,
                                excludeSemantics: true,
                                child: count > 6 || screen.width / scale < 365
                                    ? Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                        child: Text(
                                          '${now + 1} / $count',
                                          style: type(
                                            14,
                                            color: context.ink,
                                            weight: 600,
                                          ),
                                        ),
                                      )
                                    : Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          for (int i = 0; i < count; i++)
                                            AnimatedContainer(
                                              duration: context.duration(200),
                                              curve: Curves.easeOutCubic,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 3,
                                                  ),
                                              width: i == now ? 20 : 7,
                                              height: 7,
                                              decoration: BoxDecoration(
                                                color: i == now
                                                    ? deck.items[i].isActive
                                                          ? context.ink
                                                          : questColors(
                                                              deck.items[i],
                                                            ).ink(context)
                                                    // Non-text contrast of
                                                    // at least 3:1 over glass.
                                                    : context.muted.withValues(
                                                        alpha: context.dark
                                                            ? .58
                                                            : .76,
                                                      ),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                            ),
                                        ],
                                      ),
                              );
                            },
                          ),
                          arrow(true),
                        ],
                      ),
                    if (deck.browse != null)
                      TextButton.icon(
                        onPressed: deck.browse,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                        ),
                        icon: const Icon(
                          CupertinoIcons.square_grid_2x2,
                          size: 16,
                        ),
                        label: Text(
                          screen.width / scale < 365
                              ? 'Browse'
                              : deck.remaining == 1
                              ? 'Browse 1 quest'
                              : 'Browse ${deck.remaining} quests',
                          style: type(14, weight: 600),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  EdgeInsets inset = EdgeInsets.zero;

  // Neighbors recede into the board's own atmosphere, so the focused card is
  // the one clear subject and clipped text at the edges stays quiet.
  Widget veil(double depth) {
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final palette = widget.deck.items.first.illustrationPalette;
    final fog = context.dark ? palette.deep : palette.paper(false);
    return IgnorePointer(
      child: Padding(
        padding: inset,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            // Phones show only an edge, so it can fade further. Wide
            // windows keep previews readable for comparison.
            color: fog.withValues(
              alpha: (wide ? .28 : (context.dark ? .55 : .6)) * depth,
            ),
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(34),
            ),
          ),
        ),
      ),
    );
  }

  Widget arrow(bool next) => IconButton(
    tooltip: next ? 'Next quest' : 'Previous quest',
    onPressed: () => go(live + (next ? 1 : -1)),
    icon: Icon(
      next ? CupertinoIcons.chevron_right : CupertinoIcons.chevron_left,
      size: 19,
    ),
    color: context.ink,
    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
  );
}
