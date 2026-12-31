import 'dart:async';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'glass_card.dart';

enum Command {
  everyday('Everyday', CupertinoIcons.sun_max_fill),
  islamic('Islamic', CupertinoIcons.moon_stars_fill),
  impact('Impact', CupertinoIcons.heart_fill),
  active('Active quests', CupertinoIcons.flag_fill),
  progress('Progress', CupertinoIcons.chart_bar_fill),
  journal('Photo journal', CupertinoIcons.photo_on_rectangle),
  browse('Browse quests', CupertinoIcons.square_grid_2x2),
  create('New quest', CupertinoIcons.add_circled),
  join('Join with code', CupertinoIcons.person_badge_plus),
  read('Read Qur’an', CupertinoIcons.book),
  dhikr('Dhikr counter', CupertinoIcons.circle_grid_hex),
  settings('Settings', CupertinoIcons.gear_alt),
  solo('Solo quests', CupertinoIcons.person_fill),
  together('Together quests', CupertinoIcons.person_2_fill),
  surprise('Surprise me', CupertinoIcons.shuffle);

  const Command(this.title, this.icon);
  final String title;
  final IconData icon;

  List<Command> get related => switch (this) {
    everyday || impact => [browse, solo, together, surprise],
    islamic => [read, dhikr, browse, solo, together],
    active => [create, join, progress],
    progress => [journal, active, settings],
    journal => [progress, active],
    browse || solo || together || surprise => [everyday, islamic, impact],
    create || join => [active, browse],
    read || dhikr => [islamic, this == read ? dhikr : read],
    settings => [everyday, islamic, progress],
  };
}

typedef Choice = ({Command action, Command? board});

// Interpolate the two edges of the triangle between the last pointer
// position and the far submenu's near corners. Straight vertical movement
// selects the next row immediately.
bool towardSubmenu(Offset from, Offset point, Rect target) {
  if (point.dx <= from.dx || from.dx >= target.left || point.dx > target.left) {
    return false;
  }
  final progress = (point.dx - from.dx) / (target.left - from.dx);
  return point.dy >= from.dy + (target.top - from.dy) * progress &&
      point.dy <= from.dy + (target.bottom - from.dy) * progress;
}

class CommandMenu extends StatefulWidget {
  const CommandMenu({super.key});
  @override
  State<CommandMenu> createState() => _CommandMenuState();
}

class _CommandMenuState extends State<CommandMenu> {
  final panel = GlobalKey();
  final scroll = ScrollController();
  final search = FocusNode();
  Timer? pending;
  Offset? last;
  String query = '';
  int cursor = 0;
  @override
  void dispose() {
    pending?.cancel();
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  void hover(int i, Offset position) {
    final prior = last;
    final render = panel.currentContext?.findRenderObject() as RenderBox?;
    pending?.cancel();
    if (i != cursor &&
        prior != null &&
        render != null &&
        towardSubmenu(
          prior,
          position,
          render.localToGlobal(Offset.zero) & render.size,
        )) {
      pending = Timer(const Duration(milliseconds: 245), () {
        if (mounted) setState(() => cursor = i);
      });
      return;
    }
    last = position;
    if (i != cursor) setState(() => cursor = i);
  }

  void choose(Command action, [Command? parent]) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.pop<Choice>(context, (
      action: action,
      board:
          parent == Command.everyday ||
              parent == Command.islamic ||
              parent == Command.impact
          ? parent
          : null,
    ));
  }

  String normalize(String input) =>
      input.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width / context.scale >= 720;
    final row = 50.0 * context.scale.clamp(1, 2.2);
    final options = Command.values
        .where((e) => normalize(e.title).contains(normalize(query)))
        .toList();
    final picked = options.isEmpty ? null : options[cursor];
    void move(int delta) {
      if (options.isEmpty) return;
      pending?.cancel();
      setState(() => cursor = (cursor + delta) % options.length);
      if (!scroll.hasClients) return;
      final view = scroll.position;
      if (cursor * row < scroll.offset) scroll.jumpTo(cursor * row);
      if ((cursor + 1) * row > scroll.offset + view.viewportDimension) {
        scroll.jumpTo(
          ((cursor + 1) * row - view.viewportDimension).clamp(
            0.0,
            view.maxScrollExtent,
          ),
        );
      }
    }

    Widget shortcut(String text) =>
        Text(text, style: type(13, color: context.muted));
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      backgroundColor: context.colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(32),
        side: BorderSide(color: context.ink.withValues(alpha: .09)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: wide ? 680 : 470, maxHeight: 555),
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.arrowDown): () => move(1),
            const SingleActivator(LogicalKeyboardKey.arrowUp): () => move(-1),
            const SingleActivator(LogicalKeyboardKey.escape): () =>
                Navigator.maybePop(context),
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 9, 12, 7),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        focusNode: search,
                        autofocus: true,
                        autocorrect: false,
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            CupertinoIcons.search,
                            color: context.blue,
                          ),
                          border: InputBorder.none,
                          hintText: 'Find a command',
                          hintStyle: type(17, color: context.muted),
                        ),
                        textInputAction: TextInputAction.go,
                        onSubmitted: (_) {
                          if (picked != null) choose(picked);
                        },
                        onChanged: (value) {
                          pending?.cancel();
                          last = null;
                          if (scroll.hasClients) scroll.jumpTo(0);
                          setState(() {
                            query = value;
                            cursor = 0;
                          });
                        },
                      ),
                    ),
                    if (wide) shortcut('Esc'),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(
                        CupertinoIcons.xmark_circle_fill,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: picked == null
                    ? Center(
                        child: Text(
                          'No matching commands',
                          style: type(16, color: context.muted),
                        ),
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: ListView.builder(
                                controller: scroll,
                                itemExtent: row,
                                itemCount: options.length,
                                itemBuilder: (context, i) {
                                  final option = options[i];
                                  final chosen = i == cursor;
                                  final color = chosen
                                      ? context.blue
                                      : context.ink;
                                  return MouseRegion(
                                    onHover: (event) =>
                                        hover(i, event.position),
                                    child: Semantics(
                                      selected: chosen,
                                      child: TextButton(
                                        style: TextButton.styleFrom(
                                          shape: RoundedSuperellipseBorder(
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          foregroundColor: color,
                                          backgroundColor: chosen
                                              ? context.wash
                                              : null,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                          ),
                                        ),
                                        onPressed: () => choose(option),
                                        child: Row(
                                          children: [
                                            Icon(option.icon, size: 19),
                                            gap(12),
                                            Expanded(
                                              child: Text(
                                                option.title,
                                                style: type(
                                                  15,
                                                  color: color,
                                                  weight: chosen ? 600 : 500,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (chosen && wide)
                                              const Icon(
                                                CupertinoIcons.return_icon,
                                                size: 17,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          if (wide)
                            Expanded(
                              child: MouseRegion(
                                key: panel,
                                onEnter: (_) {
                                  pending?.cancel();
                                  last = null;
                                },
                                child: ColoredBox(
                                  color: context.wash,
                                  child: ListView(
                                    padding: const EdgeInsets.all(16),
                                    children: [
                                      AnimatedSwitcher(
                                        duration: context.duration(180),
                                        child: Align(
                                          key: ValueKey(picked),
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            picked.title,
                                            style: type(
                                              22,
                                              color: context.ink,
                                              weight: 600,
                                            ).copyWith(fontFamily: 'Manrope'),
                                          ),
                                        ),
                                      ),
                                      gap(14),
                                      for (final action in picked.related)
                                        TextButton.icon(
                                          style: TextButton.styleFrom(
                                            alignment: Alignment.centerLeft,
                                            minimumSize: const Size(44, 48),
                                          ),
                                          icon: Icon(action.icon, size: 18),
                                          label: Text(action.title),
                                          onPressed: () =>
                                              choose(action, picked),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
              if (wide && size.height > 520)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 22,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      shortcut('↑ ↓  Navigate'),
                      shortcut('Enter  Open'),
                      shortcut('← →  Swipe cards on board'),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
