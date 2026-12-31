import 'package:sidequest/src/shared/widgets/mode_palette.dart';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/library_page.dart';
import '../quests/presentation/screens/quest_sheets.dart';
import 'quran_repository.dart';

typedef _Place = ({Surah surah, int verse});
Box get _stats => Hive.box('stats');

TextStyle _script(BuildContext context, double size) => TextStyle(
  fontFamily: 'AmiriQuran',
  fontSize: size,
  height: 2.1,
  color: context.ink,
);

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});
  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  final search = TextEditingController();
  QuranRepository repo = QuranRepository.shared;
  bool saved = false;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> read(_Place place) async {
    FocusScope.of(context).unfocus();
    await openPage(context, _Reader(repo, place));
    if (mounted) setState(() {});
  }

  Future<void> source() async {
    String notice;
    try {
      notice = await repo.notice;
    } catch (_) {
      notice =
          'Source notice unavailable. Visit tanzil.net for license information.';
    }
    if (!mounted) return;
    await sheet<void>(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetTitle('Qur’an sources'),
          gap(12),
          Text(
            'Uthmani Arabic text from the Tanzil Project. The English translation is by Marmaduke Pickthall (1930). Both editions come from Quran JSON.',
            style: type(16, height: 1.5),
          ),
          gap(12),
          for (final site in ['tanzil.net', QuranRepository.host])
            TextButton.icon(
              onPressed: () async {
                try {
                  if (await launchUrl(Uri.https(site, '/'))) return;
                } catch (_) {}
                await Clipboard.setData(ClipboardData(text: 'https://$site/'));
                if (mounted) notify(context, 'Link copied.');
              },
              icon: const Icon(CupertinoIcons.arrow_up_right_square, size: 18),
              label: Text(site),
            ),
          gap(12),
          SelectableText(notice, style: type(14, height: 1.55, weight: 400)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LibraryPage(
    title: 'Qur’an',
    landscape: context.dark ? 'north-dark' : 'north',
    actions: [
      IconButton(
        tooltip: saved ? 'Show all surahs' : 'Bookmarks',
        onPressed: () => setState(() {
          saved = !saved;
          search.clear();
        }),
        isSelected: saved,
        color: context.blue,
        icon: Icon(
          saved ? CupertinoIcons.bookmark_fill : CupertinoIcons.bookmark,
        ),
      ),
      IconButton(
        tooltip: 'Qur’an sources',
        onPressed: source,
        icon: const Icon(CupertinoIcons.info),
      ),
    ],
    body: FutureBuilder<List<Surah>>(
      future: repo.chapters,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: ActionPill(
              'Reload surahs',
              () => setState(() => repo = QuranRepository()),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const _Skeleton();
        }
        final chapters = snapshot.requireData;
        _Place place(String key) {
          final values = key.split(':').map(int.parse).toList();
          return (surah: chapters[values.first - 1], verse: values.last);
        }

        final last = _stats.get('reader.last') as String?;
        final resume = place(last ?? '1:1');
        final query = search.text;
        final rows = <_Place>[];
        if (saved) {
          for (final key in List<String>.from(
            _stats.get('reader.saved') ?? [],
          ).reversed) {
            final item = place(key);
            if (item.surah.match(query) != null &&
                (!query.contains(':') ||
                    item.verse == item.surah.match(query))) {
              rows.add(item);
            }
          }
        } else {
          for (final s in chapters) {
            final verse = s.match(query);
            if (verse != null) rows.add((surah: s, verse: verse));
          }
        }
        final shortcut = !saved && query.isEmpty;
        return Column(
          children: [
            LibrarySearch(
              'Surah name, number or 2:255',
              search,
              (_) => setState(() {}),
            ),
            Expanded(
              child: ListView.builder(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                key: ValueKey((saved, query)),
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 40),
                itemCount: 1 + rows.length,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (shortcut)
                          Padding(
                            padding: const EdgeInsets.only(top: 3, bottom: 20),
                            child: Glass(
                              radius: 24,
                              opacity: .58,
                              tint: context.dark
                                  ? const Color(0xff176239)
                                  : const Color(0xffdcf4c4),
                              child: ListTile(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                onTap: () => read(resume),
                                leading: art('quran', 56, ModePalette.north),
                                title: Text(
                                  last == null
                                      ? 'Start reading'
                                      : 'Continue reading',
                                  style: type(
                                    14,
                                    color: context.blue,
                                    weight: 600,
                                  ),
                                ),
                                subtitle: Text(
                                  '${resume.surah.name} · ${resume.verse}',
                                  style: type(
                                    19,
                                    color: context.ink,
                                    weight: 600,
                                    spacing: -.6,
                                  ),
                                ),
                                trailing: Icon(
                                  CupertinoIcons.chevron_right,
                                  size: 18,
                                  color: context.blue,
                                ),
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          child: Text(
                            saved
                                ? 'Bookmarks'
                                : query.isEmpty
                                ? '114 surahs'
                                : 'Search results',
                            style: type(
                              17,
                              color: context.ink,
                              weight: 600,
                              spacing: -.4,
                            ),
                          ),
                        ),
                        if (rows.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(18),
                            child: Text(
                              saved && query.isEmpty
                                  ? 'Tap the bookmark beside an ayah to save it here.'
                                  : 'No match. Try a surah name or a reference like 2:255.',
                              style: type(
                                16,
                                color: context.muted,
                                height: 1.5,
                              ),
                            ),
                          ),
                      ],
                    );
                  }
                  final item = rows[i - 1], s = item.surah;
                  final compact =
                      MediaQuery.sizeOf(context).width / context.scale < 340;
                  return InkWell(
                    onTap: () => read(item),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: context.muted.withValues(alpha: .15),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 38,
                            child: Text(
                              '${s.id}',
                              style: type(14, weight: 600, color: context.blue),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.name,
                                  style: type(
                                    17,
                                    color: context.ink,
                                    weight: 600,
                                    spacing: -.35,
                                  ),
                                ),
                                gap(4),
                                Text(
                                  '${s.meaning} · ${saved || query.contains(':') ? 'Ayah ${item.verse}' : '${s.count} ayahs'}',
                                  style: type(
                                    13,
                                    color: context.muted,
                                    weight: 400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          gap(8),
                          Flexible(
                            flex: compact ? 1 : 0,
                            child: Text(
                              s.arabic,
                              textDirection: TextDirection.rtl,
                              style: _script(context, 23),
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
        );
      },
    ),
  );
}

class _Reader extends StatefulWidget {
  const _Reader(this.repo, this.place);
  final QuranRepository repo;
  final _Place place;
  @override
  State<_Reader> createState() => _ReaderState();
}

class _ReaderState extends State<_Reader> {
  late Surah surah = widget.place.surah;
  late int first = widget.place.verse;
  late Stream<Reading> reading = widget.repo.watch(surah);
  late bool english = _stats.get('reader.english', defaultValue: true);
  late int size = _stats.get('reader.size', defaultValue: 1);
  final marks = List<String>.from(_stats.get('reader.saved') ?? []);
  static const batch = 8;
  int get last => math.min(first + batch - 1, surah.count);
  final scroll = ScrollController();
  final keys = List.generate(batch, (_) => GlobalKey());
  final viewport = GlobalKey();
  late final current = ValueNotifier<int>(first);
  bool needsInitialPlace = true;
  @override
  void initState() {
    super.initState();
    scroll.addListener(track);
  }

  @override
  void dispose() {
    current.dispose();
    scroll.dispose();
    super.dispose();
  }

  void remember(int verse) {
    if (!needsInitialPlace && current.value == verse) return;
    needsInitialPlace = false;
    current.value = verse;
    _stats.put('reader.last', '${surah.id}:$verse');
  }

  void track() {
    if (scroll.hasClients &&
        scroll.position.extentAfter < 1 &&
        scroll.position.pixels > 0) {
      remember(last);
      return;
    }
    final box = viewport.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    for (int i = 0; i <= last - first; i++) {
      final item = keys[i].currentContext?.findRenderObject() as RenderBox?;
      if (item != null &&
          item.hasSize &&
          item.localToGlobal(Offset.zero).dy + item.size.height > top + 32) {
        remember(first + i);
        break;
      }
    }
  }

  void go(int verse, {Surah? chapter}) {
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {
      if (chapter != null) {
        surah = chapter;
        reading = widget.repo.watch(surah);
        needsInitialPlace = true;
      }
      first = verse;
    });
    if (chapter == null) remember(first);
  }

  Future<void> jump() async {
    final verse = await sheet<int>(context, _Jump(surah.count));
    if (mounted && verse != null) go(verse);
  }

  void options() {
    sheet<void>(
      context,
      StatefulBuilder(
        builder: (context, update) {
          return Column(
            children: [
              const SheetTitle('Reading settings'),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('English translation'),
                subtitle: const Text('Marmaduke Pickthall'),
                value: english,
                onChanged: (v) {
                  setState(() => english = v);
                  update(() {});
                  _stats.put('reader.english', v);
                },
              ),
              gap(8),
              Row(
                children: [
                  const Expanded(child: Text('Text size')),
                  for (int i = 0; i < 3; i++)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: IconButton(
                        tooltip: ['Small text', 'Medium text', 'Large text'][i],
                        style: IconButton.styleFrom(
                          backgroundColor: i == size ? context.wash : null,
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: () {
                          setState(() => size = i);
                          update(() {});
                          _stats.put('reader.size', i);
                        },
                        icon: Text(
                          'A',
                          style: type(14 + i * 4.0, color: context.blue),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget verseTile(Verse verse) {
    final tag = '${surah.id}:${verse.id}';
    final saved = marks.contains(tag);
    final parts = verseLayout(surah.id, verse);
    return Container(
      key: keys[verse.id - first],
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: context.muted.withValues(alpha: .18)),
        ),
      ),
      padding: const EdgeInsets.only(bottom: 26, top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (parts.opening.isNotEmpty) ...[
            gap(16),
            Center(
              child: SelectableText(
                parts.opening,
                key: const ValueKey('basmala'),
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: _script(
                  context,
                  27 + size * 4.0,
                ).copyWith(color: context.blue),
              ),
            ),
            gap(10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final side in [-1, 1]) ...[
                  if (side == 1)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Transform.rotate(
                        angle: .785398,
                        child: ColoredBox(
                          color: context.blue,
                          child: const SizedBox.square(dimension: 7),
                        ),
                      ),
                    ),
                  SizedBox(
                    width: 72,
                    height: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            context.blue.withValues(alpha: side < 0 ? 0 : .48),
                            context.blue.withValues(alpha: side < 0 ? .48 : 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            gap(8),
          ],
          Row(
            children: [
              Text(tag, style: type(14, color: context.blue, weight: 600)),
              const Spacer(),
              IconButton(
                tooltip: saved ? 'Remove bookmark' : 'Bookmark $tag',
                onPressed: () {
                  setState(() {
                    if (saved) {
                      marks.remove(tag);
                    } else {
                      marks.add(tag);
                    }
                  });
                  _stats.put('reader.saved', List.of(marks));
                  HapticFeedback.selectionClick();
                },
                icon: AnimatedSwitcher(
                  duration: context.duration(180),
                  transitionBuilder: (w, a) =>
                      ScaleTransition(scale: a, child: w),
                  child: Icon(
                    saved
                        ? CupertinoIcons.bookmark_fill
                        : CupertinoIcons.bookmark,
                    key: ValueKey(saved),
                    size: 21,
                    color: saved ? context.blue : context.muted,
                  ),
                ),
              ),
            ],
          ),
          if (parts.body.isNotEmpty)
            SelectableText(
              parts.body,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: _script(context, 24 + size * 5.0),
            ),
          if (english) ...[
            if (parts.body.isNotEmpty) gap(18),
            SelectableText(
              verse.english,
              style: type(
                15 + size * 2.0,
                height: 1.6,
                color: context.ink,
                weight: 400,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LibraryPage(
    title: surah.name,
    actions: [
      IconButton(
        tooltip: 'Reading settings',
        onPressed: options,
        icon: const Icon(CupertinoIcons.textformat),
      ),
    ],
    body: StreamBuilder<Reading>(
      key: ValueKey(surah.id),
      stream: reading,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: ActionPill(
              'Reload surah',
              () => setState(() => reading = widget.repo.watch(surah)),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const _Skeleton(verses: true);
        }
        final text = snapshot.requireData;
        if (needsInitialPlace) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && needsInitialPlace) remember(first);
          });
        }
        return Column(
          children: [
            ValueListenableBuilder<int>(
              valueListenable: current,
              builder: (context, verse, _) => Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${surah.id}. ${surah.meaning}',
                            style: type(14, color: context.muted),
                          ),
                        ),
                        Flexible(
                          child: TextButton.icon(
                            onPressed: jump,
                            style: TextButton.styleFrom(
                              minimumSize: const Size(44, 44),
                            ),
                            icon: const Icon(
                              CupertinoIcons.chevron_down,
                              size: 14,
                            ),
                            label: Text('Ayah $verse of ${surah.count}'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TweenAnimationBuilder<double>(
                    duration: context.duration(170),
                    curve: Curves.easeOut,
                    tween: Tween(end: verse / surah.count),
                    builder: (_, progress, _) => LinearProgressIndicator(
                      value: progress,
                      minHeight: 2,
                      color: context.blue,
                      backgroundColor: context.wash,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              key: viewport,
              child: SingleChildScrollView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 30),
                child: Column(
                  children: [
                    for (final verse in text.verses.sublist(first - 1, last))
                      verseTile(verse),
                    gap(20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        if (first > 1)
                          ActionPill(
                            'Previous',
                            () => go(math.max(1, first - batch)),
                            icon: CupertinoIcons.chevron_left,
                          ),
                        if (last < surah.count)
                          ActionPill(
                            'Next ayahs',
                            () => go(last + 1),
                            solid: true,
                          )
                        else if (surah.id < 114)
                          ActionPill('Next surah', () async {
                            final chapters = await widget.repo.chapters;
                            if (mounted) go(1, chapter: chapters[surah.id]);
                          }, solid: true)
                        else
                          ActionPill(
                            'All surahs',
                            () => Navigator.pop(context),
                            solid: true,
                          ),
                      ],
                    ),
                    gap(16),
                    Text(
                      'Tanzil Project · ${text.online ? 'Quran JSON' : 'Bundled edition'}',
                      style: type(13, color: context.muted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _Jump extends StatefulWidget {
  const _Jump(this.count);
  final int count;
  @override
  State<_Jump> createState() => _JumpState();
}

class _JumpState extends State<_Jump> {
  String entry = '';
  bool error = false;
  void submit() {
    final n = int.tryParse(entry);
    if (n == null || n < 1 || n > widget.count) {
      setState(() => error = true);
      return;
    }
    Navigator.pop(context, n);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SheetTitle('Go to ayah'),
      gap(16),
      TextField(
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Ayah number',
          hintText: '1 to ${widget.count}',
          errorText: error ? 'Enter a number from 1 to ${widget.count}.' : null,
        ),
        onChanged: (s) => entry = s,
        onSubmitted: (_) => submit(),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      ),
      gap(20),
      ActionPill('Go to ayah', submit, solid: true),
    ],
  );
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({this.verses = false});
  final bool verses;
  @override
  Widget build(BuildContext context) {
    Widget line(double width, double height) => FractionallySizedBox(
      widthFactor: width,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: context.wash,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
    return Semantics(
      label: verses ? 'Loading ayahs' : 'Loading surahs',
      liveRegion: true,
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        itemBuilder: (_, i) => Padding(
          padding: EdgeInsets.only(bottom: verses ? 40 : 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (verses)
                Align(
                  alignment: Alignment.centerRight,
                  child: line(i.isEven ? .84 : .7, 32),
                )
              else
                line(i.isEven ? .5 : .36, 20),
              gap(12),
              line(verses ? .93 : .66, 14),
              if (verses) ...[gap(9), line(.56, 14)],
            ],
          ),
        ),
      ),
    );
  }
}
