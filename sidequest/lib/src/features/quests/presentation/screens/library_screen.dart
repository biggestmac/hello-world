import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/library_page.dart';
import '../../../../shared/widgets/mode_palette.dart';
import '../../data/catalog.dart';
import '../../data/quest_model.dart';
import 'quest_card.dart';

typedef LibraryChoice = ({QuestModel quest, bool invite});

List<QuestModel> libraryQuests(Board board, Set<String> active) {
  final count = board.count;
  final now = DateTime.now();
  // New additions lead the library. Numbering on old invitations stays stable.
  return List.generate(
    count,
    (i) => suggestion(
      (i + 24) % count,
      now,
      islamic: board == Board.islamic,
      impact: board == Board.impact,
    ),
  )..removeWhere((q) => active.contains(q.invite));
}

class QuestLibrary extends StatefulWidget {
  const QuestLibrary(this.board, this.items, this.filter, {super.key});
  final Board board;
  final List<QuestModel> items;
  final int filter;
  @override
  State<QuestLibrary> createState() => _QuestLibraryState();
}

class _QuestLibraryState extends State<QuestLibrary> {
  final search = TextEditingController();
  late int filter = widget.filter;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void open(QuestModel q) {
    FocusScope.of(context).unfocus();
    showQuestDetails(
      context,
      q,
      onAction: () => Navigator.pop(context, (quest: q, invite: false)),
      onInvite: () => Navigator.pop(context, (quest: q, invite: true)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final needle = search.text.toLowerCase().trim();
    final shown = widget.items
        .where(
          (q) =>
              (filter == 0 || q.group == categories[filter - 1]) &&
              '${q.title} ${q.description} ${q.topic}'.toLowerCase().contains(
                needle,
              ),
        )
        .toList();
    return LibraryPage(
      title: widget.board == Board.impact
          ? 'Impact quests'
          : widget.board == Board.islamic
          ? 'Islamic quests'
          : 'Everyday quests',
      landscape: widget.board.palette.scene(context.dark),
      body: Column(
        children: [
          LibrarySearch('Search quests', search, (_) => setState(() {})),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: CupertinoSlidingSegmentedControl<int>(
                groupValue: filter,
                backgroundColor: context.wash,
                thumbColor: context.colors.surface,
                onValueChanged: (n) {
                  if (n != null) setState(() => filter = n);
                },
                children: {
                  for (final (i, label) in ['All', ...categories].indexed)
                    i: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          style: type(
                            15,
                            color: i == filter ? context.blue : context.ink,
                            weight: 600,
                          ),
                        ),
                      ),
                    ),
                },
              ),
            ),
          ),
          gap(10),
          Expanded(
            child: shown.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Text(
                        widget.items.isEmpty
                            ? 'All quests are active.'
                            : 'No quests found. Try another word or filter.',
                        style: type(16, color: context.muted),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    key: ValueKey((needle, filter)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    itemCount: shown.length,
                    itemBuilder: (context, i) {
                      final q = shown[i], colors = questColors(q);
                      return ListTile(
                        onTap: () => open(q),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 6,
                        ),
                        leading: Container(
                          width: 56,
                          height: 56,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: colors.tint(context),
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: art(q.art, 46, widget.board.palette),
                        ),
                        title: Text(
                          q.title,
                          style: type(
                            17,
                            color: context.ink,
                            weight: 600,
                            spacing: -.4,
                          ),
                        ),
                        subtitle: Text(
                          '${q.group} · ${q.topic}',
                          style: type(14, color: context.muted),
                        ),
                        trailing: Icon(
                          CupertinoIcons.chevron_right,
                          size: 16,
                          color: context.muted,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
