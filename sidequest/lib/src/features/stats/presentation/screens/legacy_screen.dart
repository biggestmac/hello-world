import 'package:sidequest/src/shared/widgets/mode_palette.dart';
import '../../../../shared/widgets/library_page.dart';
import 'photo_journal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../quests/data/catalog.dart';
import '../../../quests/logic/quest_provider.dart';
import '../../../../shared/widgets/glass_card.dart';

class LegacyScreen extends StatelessWidget {
  const LegacyScreen(this.data, {super.key});
  final QuestState data;
  @override
  Widget build(BuildContext context) {
    final today = data.today;
    final dates = List.generate(
      7,
      (i) =>
          DateTime(today.year, today.month, today.day - today.weekday + 1 + i),
    );
    final current = ranks[data.rank];
    final next = data.rank + 1 == ranks.length ? null : ranks[data.rank + 1];
    final heading = type(20, weight: 600, spacing: -.5);
    final rank = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          next == null
              ? 'Highest rank reached'
              : '${next.$2 - data.totalXp} XP to ${next.$1}',
          style: heading,
        ),
        gap(8),
        Text(
          data.islamic
              ? 'XP tracks activity in Sidequest. Only Allah knows the reward for a deed.'
              : 'Finish a quest on any board to earn XP. Your first one each day adds to your streak.',
          style: type(14, weight: 400, color: context.muted, height: 1.4),
        ),
        gap(16),
        TweenAnimationBuilder<double>(
          tween: Tween(
            begin: 0,
            end: next == null
                ? 1
                : (data.totalXp - current.$2) / (next.$2 - current.$2),
          ),
          curve: Curves.easeOutCubic,
          duration: context.duration(750),
          builder: (context, value, _) => LinearProgressIndicator(
            value: value,
            backgroundColor: context.wash,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        gap(8),
        Row(
          children: [
            Expanded(
              child: Text(current.$1, style: type(14, color: context.muted)),
            ),
            if (next != null)
              Text('${next.$2} XP', style: type(14, color: context.muted)),
          ],
        ),
      ],
    );
    final week = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('This week', style: heading),
        gap(16),
        Row(
          children: [
            for (final (i, d) in dates.indexed)
              Expanded(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: context.still ? 1 : 0, end: 1),
                  duration: context.duration(670),
                  curve: Interval(
                    .065 * i,
                    .065 * i + .60,
                    curve: Curves.easeOutBack,
                  ),
                  child: weekday(context, d),
                  builder: (_, t, child) => Transform.translate(
                    offset: Offset(0, 12 * (1 - t)),
                    child: Transform.scale(scale: .82 + .18 * t, child: child),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Glass(
                opacity: .68,
                radius: 28,
                padding: const EdgeInsets.all(20),
                child: LayoutBuilder(
                  builder: (context, c) {
                    if (c.maxWidth / context.scale < 720) {
                      return Column(children: [rank, gap(24), week]);
                    }
                    return Row(
                      children: [
                        Expanded(flex: 2, child: rank),
                        gap(48),
                        Expanded(flex: 3, child: week),
                      ],
                    );
                  },
                ),
              ),
              gap(14),
              JournalLink(data),
              gap(26),
              Text(
                'Completed quests',
                style: type(
                  24,
                  weight: 600,
                  spacing: -.6,
                ).copyWith(fontFamily: 'Manrope'),
              ),
              gap(12),
              if (data.completedQuests.isEmpty)
                Text(
                  'Finish a quest to see it here.',
                  style: type(16, color: context.muted),
                ),
            ],
          ),
        ),
        SliverList.builder(
          itemCount: data.completedQuests.length,
          itemBuilder: (context, i) {
            final q = data.completedQuests[i];
            final date = data.finishes[q.id];
            final hasPhoto = hasJournalPhoto(q.id);
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: hasPhoto
                  ? SizedBox.square(dimension: 48, child: JournalImage(q))
                  : art(q.art, 48, ModePalette.graphite),
              title: Text(q.title, style: type(16, weight: 600)),
              subtitle: date == null
                  ? null
                  : Text(DateFormat.yMMMd().format(date)),
              trailing: Text(
                '+${q.xpReward} XP',
                style: type(14, color: context.blue, weight: 600),
              ),
              onTap: hasPhoto
                  ? () => openPage(context, PhotoViewer(data, q.id))
                  : null,
            );
          },
        ),
      ],
    );
  }

  Widget weekday(BuildContext context, DateTime d) {
    final done = data.weeklyHistory[d] == 'completed';
    final today = d == data.today;
    final active = done || today;
    final tint = active ? context.blue : context.muted;
    return Semantics(
      label:
          '${DateFormat.MMMMEEEEd().format(d)}, ${done ? 'quest completed' : 'no completions'}',
      excludeSemantics: true,
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              DateFormat('EEE').format(d),
              style: type(13, color: tint),
            ),
          ),
          gap(4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${d.day}',
              style: type(
                16,
                weight: 600,
                color: today ? context.blue : context.ink,
              ),
            ),
          ),
          gap(8),
          SizedBox(
            height: 24,
            child: Row(
              children: [
                Expanded(
                  child: d.weekday == DateTime.monday
                      ? const SizedBox()
                      : _trail(context),
                ),
                if (done)
                  Icon(
                    CupertinoIcons.check_mark_circled_solid,
                    color: context.blue,
                    size: 22,
                  )
                else
                  Container(
                    width: today ? 14 : 8,
                    height: today ? 14 : 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: today ? null : tint.withValues(alpha: .36),
                      border: today ? Border.all(width: 2, color: tint) : null,
                    ),
                  ),
                Expanded(
                  child: d.weekday == DateTime.sunday
                      ? const SizedBox()
                      : _trail(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _trail(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    color: context.muted.withValues(alpha: .28),
  );
}
