import 'dart:math' as math;
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import '../../../../shared/widgets/mode_palette.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../../../shared/widgets/artwork.dart'
    if (dart.library.js_interop) '../../../../shared/widgets/artwork_web.dart';
import '../../../../shared/widgets/celebration.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/library_page.dart';
import '../../../quests/data/catalog.dart';
import '../../../quests/presentation/screens/impact.dart';
import '../../../quests/data/quest_model.dart';
import '../../../quests/data/quest_photo.dart';
import '../../../quests/logic/quest_provider.dart';

LazyBox<Uint8List> get _box => Hive.lazyBox<Uint8List>(photoBoxName);
bool hasJournalPhoto(String id) => _box.containsKey(id);
List<QuestModel> _entries(QuestState state) =>
    state.completedQuests.where((q) => _box.containsKey(q.id)).toList();
String _count(int n) => n == 1 ? '1 photo' : '$n photos';

class JournalLink extends StatelessWidget {
  const JournalLink(this.data, {super.key});
  final QuestState data;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _box.listenable(),
    builder: (context, _, child) {
      final photos = _entries(data);
      return Glass(
        radius: 26,
        opacity: .78,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => openPage(context, const PhotoJournal()),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
              child: Row(
                children: [
                  SizedBox(
                    width: 64,
                    height: 62,
                    child: photos.isEmpty
                        ? art('instant', 56, ModePalette.graphite)
                        : Stack(
                            alignment: Alignment.center,
                            children: [
                              for (
                                int i = math.min(2, photos.length - 1);
                                i >= 0;
                                i--
                              )
                                Transform.translate(
                                  offset: Offset(7.0 * i - 4, 0),
                                  child: Transform.rotate(
                                    angle: -.095 + i * .15,
                                    child: Container(
                                      width: 49,
                                      height: 56,
                                      padding: const EdgeInsets.fromLTRB(
                                        3,
                                        3,
                                        3,
                                        7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(6),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 5,
                                            offset: Offset(1, 3),
                                          ),
                                        ],
                                      ),
                                      child: JournalImage(photos[i], radius: 3),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                  ),
                  gap(14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Photo journal',
                          style: type(
                            20,
                            weight: 600,
                            color: context.ink,
                            spacing: -.5,
                          ).copyWith(fontFamily: 'Manrope'),
                        ),
                        gap(4),
                        Text(
                          photos.isEmpty
                              ? 'Your quest photos will appear here.'
                              : _count(photos.length),
                          style: type(14, color: context.muted),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    CupertinoIcons.chevron_right,
                    color: context.muted,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

// Only decode visible pages. Keep the same Future when an unrelated setting
// changes, and re-read when Flutter reuses a grid cell for a different quest.
class JournalImage extends StatefulWidget {
  const JournalImage(
    this.quest, {
    super.key,
    this.radius = 10,
    this.fit = BoxFit.cover,
  });
  final QuestModel quest;
  final double radius;
  final BoxFit fit;
  @override
  State<JournalImage> createState() => _JournalImageState();
}

class _JournalImageState extends State<JournalImage> {
  late Future<Uint8List?> bytes = _box.get(widget.quest.id);
  @override
  void didUpdateWidget(JournalImage old) {
    super.didUpdateWidget(old);
    if (old.quest.id != widget.quest.id) {
      bytes = _box.get(widget.quest.id);
    }
  }

  @override
  Widget build(BuildContext context) => ClipRSuperellipse(
    borderRadius: BorderRadius.circular(widget.radius),
    child: FutureBuilder<Uint8List?>(
      key: ValueKey(widget.quest.id),
      future: bytes,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return Image(
            image: photoImage(snapshot.requireData!),
            fit: widget.fit,
            semanticLabel: 'Photo for ${widget.quest.title}',
            errorBuilder: (_, _, _) => const Center(
              child: Icon(CupertinoIcons.exclamationmark_triangle),
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.done) {
          return Center(
            child: IconButton(
              tooltip: 'Retry photo',
              icon: const Icon(CupertinoIcons.refresh),
              onPressed: () =>
                  setState(() => bytes = _box.get(widget.quest.id)),
            ),
          );
        }
        return ColoredBox(color: context.wash);
      },
    ),
  );
}

class PhotoJournal extends ConsumerStatefulWidget {
  const PhotoJournal({super.key, this.celebrate = false});
  final bool celebrate;
  @override
  ConsumerState<PhotoJournal> createState() => _PhotoJournalState();
}

class _PhotoJournalState extends ConsumerState<PhotoJournal> {
  bool grid = false;
  late bool celebrate = widget.celebrate;
  final scroll = ScrollController();
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(questProvider);
    final photos = _entries(data);
    final width = MediaQuery.sizeOf(context).width;
    final perRow = photos.length < 2
        ? 1
        : grid
        ? (width / 165).floor().clamp(2, 5)
        : width > 820
        ? 2
        : 1;
    final paper = Theme.of(context).scaffoldBackgroundColor;
    final count = photos.length;
    final month = DateFormat('MMMM yyyy');
    final rows = <List<int>>[];
    final markers = <int>{};
    DateTime date(int index) =>
        data.finishes[photos[index].id] ?? photos[index].createdAt;
    for (int i = 0; i < count; i++) {
      final startMonth =
          i == 0 ||
          date(i).month != date(i - 1).month ||
          date(i).year != date(i - 1).year;
      if (startMonth) markers.add(i);
      if (startMonth || rows.last.length == perRow) rows.add([]);
      rows.last.add(i);
    }
    return Scaffold(
      backgroundColor: paper,
      body: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.colors.primaryContainer,
                  paper,
                  context.colors.surface,
                ],
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1060),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                      child: Row(
                        children: [
                          Glass(
                            child: IconButton(
                              tooltip: 'Back',
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(
                                CupertinoIcons.chevron_left,
                                size: 21,
                              ),
                            ),
                          ),
                          gap(10),
                          Expanded(
                            child: Column(
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    'Photo journal',
                                    textAlign: TextAlign.center,
                                    style: type(
                                      23,
                                      weight: 600,
                                      color: context.ink,
                                      spacing: -.5,
                                    ).copyWith(fontFamily: 'Manrope'),
                                  ),
                                ),
                                gap(3),
                                Text(
                                  '${_count(count)}  ·  Private',
                                  textAlign: TextAlign.center,
                                  style: type(13, color: context.muted),
                                ),
                              ],
                            ),
                          ),
                          gap(10),
                          Glass(
                            child: IconButton(
                              tooltip: grid ? 'Large photos' : 'Photo grid',
                              onPressed: () {
                                if (scroll.hasClients) scroll.jumpTo(0);
                                setState(() => grid = !grid);
                              },
                              icon: AnimatedSwitcher(
                                duration: context.duration(200),
                                child: Icon(
                                  grid
                                      ? CupertinoIcons.rectangle_stack
                                      : CupertinoIcons.square_grid_2x2,
                                  key: ValueKey(grid),
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: count == 0
                          ? Center(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(30),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    art('instant', 148, ModePalette.graphite),
                                    gap(24),
                                    Text(
                                      'Your first photo',
                                      style: type(
                                        26,
                                        color: context.ink,
                                        weight: 600,
                                      ).copyWith(fontFamily: 'Manrope'),
                                    ),
                                    gap(8),
                                    Text(
                                      'Finish a quest with a photo to start your journal.',
                                      style: type(16, color: context.muted),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.builder(
                              controller: scroll,
                              physics: const BouncingScrollPhysics(
                                parent: AlwaysScrollableScrollPhysics(),
                              ),
                              padding: EdgeInsets.fromLTRB(
                                grid ? 14 : 22,
                                8,
                                grid ? 14 : 22,
                                44,
                              ),
                              itemCount: rows.length,
                              itemBuilder: (context, r) {
                                final row = rows[r];
                                return Center(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: perRow == 1 ? 500 : 1000,
                                    ),
                                    child: Column(
                                      children: [
                                        if (markers.contains(row.first))
                                          Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                              3,
                                              14,
                                              3,
                                              22,
                                            ),
                                            child: Row(
                                              children: [
                                                Text(
                                                  month.format(date(row.first)),
                                                  style: type(
                                                    17,
                                                    color: context.ink,
                                                    weight: 600,
                                                    spacing: -.45,
                                                  ),
                                                ),
                                                gap(14),
                                                Expanded(
                                                  child: Divider(
                                                    color: context.muted
                                                        .withValues(alpha: .26),
                                                  ),
                                                ),
                                                gap(10),
                                                Icon(
                                                  CupertinoIcons.sparkles,
                                                  size: 18,
                                                  color: context.blue,
                                                ),
                                              ],
                                            ),
                                          ),
                                        Padding(
                                          padding: EdgeInsets.only(
                                            bottom: grid ? 12 : 32,
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              for (
                                                int col = 0;
                                                col < perRow;
                                                col++
                                              ) ...[
                                                if (col > 0)
                                                  gap(grid ? 10 : 28),
                                                Expanded(
                                                  child: col >= row.length
                                                      ? const SizedBox()
                                                      : _Print(
                                                          key: ValueKey((
                                                            photos[row[col]].id,
                                                            grid,
                                                          )),
                                                          quest:
                                                              photos[row[col]],
                                                          date: date(row[col]),
                                                          grid: grid,
                                                          index: row[col],
                                                          open: () => openPage(
                                                            context,
                                                            PhotoViewer(
                                                              data,
                                                              photos[row[col]]
                                                                  .id,
                                                            ),
                                                          ),
                                                        ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (celebrate && !context.still)
            IgnorePointer(
              child: Celebration(
                onEnd: () {
                  if (mounted) setState(() => celebrate = false);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _Print extends StatelessWidget {
  const _Print({
    super.key,
    required this.quest,
    required this.date,
    required this.grid,
    required this.index,
    required this.open,
  });
  final QuestModel quest;
  final DateTime date;
  final bool grid;
  final int index;
  final VoidCallback open;
  @override
  Widget build(BuildContext context) {
    final ink = context.ink;
    final surface = context.dark ? context.colors.surface : Colors.white;
    final angle = grid || context.still
        ? 0.0
        : index.isEven
        ? -.021
        : .024;
    final radius = BorderRadius.circular(grid ? 14 : 20);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: context.still ? 1 : 0, end: 1),
      duration: context.duration(420),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Transform.translate(
        offset: Offset(0, 14 * (1 - t)),
        child: Transform.rotate(
          angle: angle * t,
          child: Transform.scale(scale: .975 + .025 * t, child: child),
        ),
      ),
      child: Semantics(
        button: true,
        label: 'Open ${quest.title}, ${DateFormat.yMMMd().format(date)}',
        excludeSemantics: true,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Material(
              color: surface,
              shadowColor: const Color(0x632f433e),
              elevation: grid ? 2 : 7,
              shape: RoundedSuperellipseBorder(
                borderRadius: radius,
                side: BorderSide(
                  color: Colors.white.withValues(
                    alpha: context.dark ? .14 : .9,
                  ),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: open,
                child: Padding(
                  padding: EdgeInsets.all(grid ? 6 : 11),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AspectRatio(
                        aspectRatio: grid ? 1 : 1.08,
                        child: HeroMode(
                          enabled: !context.still,
                          child: Hero(
                            tag: ('journal-photo', quest.id),
                            transitionOnUserGestures: true,
                            child: JournalImage(quest, radius: grid ? 9 : 12),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          grid ? 4 : 7,
                          grid ? 8 : 16,
                          grid ? 4 : 6,
                          grid ? 4 : 7,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    quest.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: type(
                                      grid ? 15 : 25,
                                      weight: 600,
                                      color: ink,
                                      spacing: -.55,
                                    ).copyWith(fontFamily: 'Manrope'),
                                  ),
                                  gap(grid ? 3 : 6),
                                  Text(
                                    (quest.impact && !grid
                                            ? 'Impact notes  ·  '
                                            : '') +
                                        DateFormat(
                                          grid ? 'MMM d' : 'EEEE, MMM d',
                                        ).format(date),
                                    style: type(
                                      grid ? 12 : 14,
                                      color: context.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!grid) ...[
                              gap(8),
                              Transform.rotate(
                                angle: .11,
                                child: art(quest.art, 49, ModePalette.graphite),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (!grid)
              Positioned(
                top: -8,
                child: IgnorePointer(
                  child: Transform.rotate(
                    angle: index.isEven ? .065 : -.048,
                    child: Container(
                      width: 82,
                      height: 21,
                      decoration: BoxDecoration(
                        color: quest.board.palette.bright.withValues(
                          alpha: .84,
                        ),
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .35),
                        ),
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

class PhotoViewer extends StatefulWidget {
  const PhotoViewer(this.data, this.initial, {super.key});
  final QuestState data;
  final String initial;
  @override
  State<PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<PhotoViewer> {
  late final entries = _entries(widget.data);
  late int current = math.max(
    0,
    entries.indexWhere((q) => q.id == widget.initial),
  );
  late final pages = PageController(initialPage: current);
  bool zoom = false;
  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void go(int i) {
    if (zoom || i < 0 || i >= entries.length) return;
    if (context.still) {
      pages.jumpToPage(i);
    } else {
      pages.animateToPage(
        i,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = entries[current];
    final date = widget.data.finishes[q.id] ?? q.createdAt;
    Widget button(String label, IconData icon, VoidCallback? onTap) =>
        IconButton(
          tooltip: label,
          onPressed: onTap,
          color: Colors.white,
          disabledColor: Colors.white30,
          icon: Icon(icon, size: 22),
        );
    return Scaffold(
      backgroundColor: const Color(0xff070f11),
      body: SafeArea(
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                go(current - 1),
            const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                go(current + 1),
            const SingleActivator(LogicalKeyboardKey.escape): () =>
                Navigator.pop(context),
          },
          child: Focus(
            autofocus: true,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      button(
                        'Close photo',
                        CupertinoIcons.xmark,
                        () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          DateFormat.yMMMMd().format(date),
                          textAlign: TextAlign.center,
                          style: type(15, color: Colors.white, weight: 600),
                        ),
                      ),
                      button(
                        zoom ? 'Fit photo' : 'Zoom photo',
                        zoom ? CupertinoIcons.zoom_out : CupertinoIcons.zoom_in,
                        () => setState(() => zoom = !zoom),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: pages,
                    itemCount: entries.length,
                    onPageChanged: (i) => setState(() => current = i),
                    physics: zoom ? const NeverScrollableScrollPhysics() : null,
                    itemBuilder: (_, i) {
                      final picture = HeroMode(
                        enabled: !context.still && !zoom && current == i,
                        child: Hero(
                          tag: ('journal-photo', entries[i].id),
                          transitionOnUserGestures: true,
                          child: JournalImage(
                            entries[i],
                            fit: BoxFit.contain,
                            radius: 0,
                          ),
                        ),
                      );
                      if (zoom && i == current) {
                        return InteractiveViewer(maxScale: 5, child: picture);
                      }
                      return GestureDetector(
                        onDoubleTap: () => setState(() => zoom = true),
                        child: picture,
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 2),
                  child: Text(
                    q.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: type(
                      24,
                      color: Colors.white,
                      weight: 600,
                    ).copyWith(fontFamily: 'Manrope'),
                  ),
                ),
                if (widget.data.notes.containsKey(q.id))
                  TextButton.icon(
                    onPressed: () => sheet<void>(
                      context,
                      ImpactNotes(
                        q,
                        widget.data.finishes[q.id] ?? q.createdAt,
                        widget.data.notes[q.id]!,
                      ),
                    ),
                    icon: const Icon(CupertinoIcons.doc_text, size: 18),
                    label: const Text('Impact notes'),
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                  ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (entries.length > 1)
                        button(
                          'Previous photo',
                          CupertinoIcons.chevron_left,
                          current == 0 || zoom ? null : () => go(current - 1),
                        ),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            zoom
                                ? 'Pinch to zoom'
                                : '${current + 1} of ${entries.length}',
                            style: type(15, color: Colors.white70),
                          ),
                        ),
                      ),
                      if (entries.length > 1)
                        button(
                          'Next photo',
                          CupertinoIcons.chevron_right,
                          current == entries.length - 1 || zoom
                              ? null
                              : () => go(current + 1),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
