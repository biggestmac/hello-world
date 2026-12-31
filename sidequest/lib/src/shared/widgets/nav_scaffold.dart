import 'artwork.dart' if (dart.library.js_interop) 'artwork_web.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'dart:async';
import 'dart:math' as math;
import '../../features/quests/presentation/screens/library_screen.dart';
import '../../features/quests/presentation/screens/quest_card.dart';
import 'library_page.dart';
import '../../features/stats/presentation/screens/photo_journal.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/quests/data/quest_model.dart';
import '../../features/quests/data/catalog.dart';
import '../../features/quests/logic/quest_provider.dart';
import '../../features/quests/presentation/screens/the_board_screen.dart';
import '../../features/quests/presentation/screens/active_quests_screen.dart';
import '../../features/quests/presentation/screens/quest_sheets.dart';
import '../../features/stats/presentation/screens/legacy_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/quests/presentation/invite/invite_stub.dart'
    if (dart.library.js_interop) '../../features/quests/presentation/invite/invite_web.dart';
import '../../features/settings/logic/settings_provider.dart';
import 'global_header.dart';
import '../../features/quests/data/quest_photo.dart';
import '../../features/quests/presentation/screens/photo_sheet.dart';
import 'command_menu.dart';
import '../../features/dhikr/dhikr_sheet.dart';
import '../../features/quran/quran_screen.dart';
import '../../features/quran/quran_repository.dart';
import 'scenery.dart';
import 'mode_palette.dart';
import '../../features/quests/presentation/screens/impact.dart';
import 'glass_card.dart';

// Utility tabs have their own chrome, independent of the remembered deck.
final sectionProvider = StateProvider<int>((ref) => 0);

class NavScaffold extends ConsumerStatefulWidget {
  const NavScaffold({super.key});
  @override
  ConsumerState<NavScaffold> createState() => _NavScaffoldState();
}

class _NavScaffoldState extends ConsumerState<NavScaffold>
    with WidgetsBindingObserver {
  int get index => ref.read(sectionProvider);
  int filter = 0;
  final scroll = ScrollController();
  late Timer tick;
  QuestNotifier get quests => ref.read(questProvider.notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(handleCommand);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Warm the boards and the surah index after the first frame.
      unawaited(warmIndex());
      unawaited(recoverPhoto());
      final dark = context.dark;
      for (final name in [
        for (final board in Board.values) board.palette.scene(dark),
        'outings',
        for (final palette in ModePalette.values) '${palette.asset}-mark',
        'community',
        'faith',
      ]) {
        precacheImage(artwork('assets/ui/$name.webp'), context);
      }
    });
    tick = Timer.periodic(const Duration(seconds: 20), (_) => refresh());
    if (kIsWeb && Uri.base.fragment.startsWith('join=')) {
      final code = Uri.base.fragment.substring(5);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          SystemNavigator.routeInformationUpdated(
            uri: Uri.parse('/'),
            replace: true,
          );
          editor(code);
        }
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  @override
  Future<bool> didPushRouteInformation(
    RouteInformation routeInformation,
  ) async {
    final route = routeInformation.uri.toString().replaceFirst(
      RegExp(r'^/'),
      '',
    );
    if (route.startsWith('join=')) {
      SystemNavigator.routeInformationUpdated(
        uri: Uri.parse('/'),
        replace: true,
      );
      editor(route.substring(5));
      return true;
    }
    return false;
  }

  void refresh() {
    quests.refresh();
    if (index == 1) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    HardwareKeyboard.instance.removeHandler(handleCommand);
    tick.cancel();
    actionLock?.cancel();
    scroll.dispose();
    super.dispose();
  }

  Future<void> warmIndex() async {
    try {
      await QuranRepository.shared.chapters;
    } catch (_) {
      // The reader has a retry action if assets are unavailable at startup.
    }
  }

  bool menuOpen = false;
  bool handleCommand(KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.keyK ||
        !(keys.isMetaPressed || keys.isControlPressed) ||
        _previewing ||
        _reviewing) {
      return false;
    }
    if (!menuOpen) commands();
    return true;
  }

  Future<void> settings() async {
    if (await sheet<bool>(context, const SettingsScreen()) == true && mounted) {
      select(0);
    }
  }

  Future<void> commands() async {
    if (menuOpen) return;
    menuOpen = true;
    final result = await showDialog<Choice>(
      context: context,
      barrierColor: const Color(0x69052225),
      builder: (_) => const CommandMenu(),
    );
    menuOpen = false;
    if (!mounted || result == null) return;
    final nav = Navigator.of(context);
    nav.popUntil((route) => route.isFirst);
    if (result.board != null) tab(result.board!.index);
    final action = result.action;
    switch (action) {
      case Command.everyday:
        tab(0);
      case Command.islamic:
        tab(1);
      case Command.impact:
        tab(2);
      case Command.active:
        tab(3);
      case Command.progress:
        tab(4);
      case Command.journal:
        openPage(context, const PhotoJournal());
      case Command.browse:
        library();
      case Command.create:
        editor();
      case Command.join:
        editor('');
      case Command.read:
        openPage(context, const QuranScreen());
      case Command.dhikr:
        sheet<void>(context, const DhikrSheet());
      case Command.settings:
        settings();
      case Command.solo:
      case Command.together:
        select(0);
        setState(() => filter = action == Command.solo ? 1 : 2);
      case Command.surprise:
        library(surprise: true);
    }
  }

  void select(int next) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {
      ref.read(sectionProvider.notifier).state = next;
      filter = 0;
    });
  }

  String? lastSurprise;
  void tab(int i) {
    if (i < Board.values.length) quests.selectBoard(Board.values[i]);
    select(i < Board.values.length ? 0 : i - 2);
  }

  Future<void> library({bool surprise = false}) async {
    final data = ref.read(questProvider);
    final options = libraryQuests(
      data.board,
      data.activeQuests.map((q) => q.invite).toSet(),
    );
    if (surprise) {
      final pool = options
          .where((q) => filter == 0 || q.group == categories[filter - 1])
          .toList();
      if (pool.isEmpty) {
        notify(context, 'All matching quests are active.');
        return;
      }
      if (pool.length > 1) pool.removeWhere((q) => q.invite == lastSurprise);
      final q = pool[math.Random().nextInt(pool.length)];
      lastSurprise = q.invite;
      await showQuestDetails(
        context,
        q,
        surprise: true,
        onAction: () => start(q, external: true),
        onInvite: () => invite(q, external: true),
      );
      return;
    }
    final choice = await openPage<LibraryChoice>(
      context,
      QuestLibrary(data.board, options, filter),
    );
    if (!mounted || choice == null) return;
    if (choice.invite) {
      await invite(choice.quest, external: true);
    } else {
      start(choice.quest, external: true);
    }
  }

  bool _previewing = false;
  Future<void> editor([String? initial]) async {
    if (_previewing) return;
    QuestModel? q;
    final incoming = initial == null
        ? null
        : parseInvite(initial, DateTime.now());
    final glass = ref.read(settingsProvider).glass;
    if (incoming != null &&
        !incoming.impact &&
        glass > 0 &&
        !MediaQuery.highContrastOf(context)) {
      _previewing = true;
      final accepted = await previewLink(
        incoming,
        context.dark,
        context.still,
        glass,
      );
      _previewing = false;
      if (!mounted || accepted == false) return;
      if (accepted == true) q = incoming;
    }
    q ??= await sheet<QuestModel>(
      context,
      QuestEditor(
        initial: initial,
        impact: index == 0 && ref.read(questProvider).impact,
      ),
    );
    if (!mounted || q == null) return;
    if (q.impact) {
      await start(q, external: true);
      return;
    }
    final started = quests.start(q, external: true);
    select(1);
    if (!started) notify(context, 'You already started this quest.');
  }

  Timer? actionLock;
  bool acceptTap() {
    if (actionLock?.isActive == true) return false;
    actionLock = Timer(const Duration(milliseconds: 320), () {});
    return true;
  }

  Future<void> start(QuestModel q, {bool external = false}) async {
    if (!acceptTap()) return;
    final plan = q.impact
        ? await sheet<List<String>>(context, ImpactPlan(q))
        : <String>[];
    if (!mounted || plan == null) return;
    final started = quests.start(q, external: external, plan: plan);
    if (started && q.impact) select(1);
    if (started) {
      HapticFeedback.selectionClick();
    }
    notify(
      context,
      started
          ? q.impact
                ? 'Plan saved. Return when you’ve taken action.'
                : 'Add a photo within 24 hours to finish.'
          : 'Check your active quests.',
      action: 'View',
      onTap: () => select(1),
    );
  }

  bool _reviewing = false;
  Future<void> recoverPhoto() async {
    try {
      final recovered = await ref.read(photoPickerProvider).recover();
      if (!mounted || recovered == null) return;
      quests.refresh();
      final q = ref
          .read(questProvider)
          .activeQuests
          .where((q) => q.id == recovered.id)
          .firstOrNull;
      if (q == null) return;
      select(1);
      await complete(q, recovered: recovered.photo);
    } catch (_) {
      if (mounted) notify(context, 'Choose your quest photo again.');
    }
  }

  Future<void> complete(QuestModel q, {QuestPhoto? recovered}) async {
    if (_reviewing) return;
    _reviewing = true;
    bool? done;
    try {
      done = await sheet<bool>(context, PhotoSheet(q, recovered: recovered));
    } finally {
      _reviewing = false;
    }
    if (!mounted || done == null) return;
    if (done) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      await openPage(context, const PhotoJournal(celebrate: true));
    } else {
      notify(context, 'This quest has ended.');
    }
  }

  Future<void> invite(QuestModel q, {bool external = false}) async {
    final result = await sheet<bool>(context, InviteSheet(q));
    if (mounted && result == true) start(q, external: external);
  }

  void undoable(
    String message,
    bool Function()? undo, [
    VoidCallback? restored,
  ]) {
    if (undo == null) return;
    notify(
      context,
      message,
      action: 'Undo',
      onTap: () {
        if (!mounted) return;
        if (undo()) {
          restored?.call();
        } else {
          notify(context, 'The board changed. Your latest changes are safe.');
        }
      },
    );
  }

  void leave(QuestModel q) => undoable('Left “${q.title}”', quests.leave(q));

  void shuffle() {
    final previous = filter;
    final undo = quests.shuffleQuests();
    setState(() => filter = 0);
    undoable('Board shuffled', undo, () => setState(() => filter = previous));
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(questProvider);
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < 990 || width < context.scale * 1000;
    final margin = width < 600
        ? 16.0
        : width < 950
        ? 28.0
        : ((width - 1120) / 2).clamp(40.0, double.infinity);
    final items = index == 1
        ? data.activeQuests.reversed.toList()
        : data.availableQuests
              .where((q) => filter == 0 || q.group == categories[filter - 1])
              .toList();
    final filtered = data.availableQuests.isNotEmpty;
    final remaining =
        data.board.count -
        data.activeQuests
            .where((q) => q.suggested && q.board == data.board)
            .length;
    final safe = MediaQuery.paddingOf(context);
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Scenery(
              index == 0 ? data.board.palette : ModePalette.graphite,
            ),
          ),
          CustomScrollView(
            controller: scroll,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    math.max(safe.left + 8, margin),
                    safe.top + (mobile ? 12 : 20),
                    math.max(safe.right + 8, margin),
                    mobile ? 8 : 14,
                  ),
                  child: GlobalHeader(
                    index: index,
                    data: data,
                    mobile: mobile,
                    select: tab,
                    surprise: () => library(surprise: !data.impact),
                    add: () => editor(),
                    settings: settings,
                    commands: commands,
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  0,
                  0,
                  0,
                  safe.bottom + (mobile ? 96 : 32),
                ),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    if (data.saveError)
                      SliverToBoxAdapter(
                        child: ActionPill(
                          'Changes not saved. Retry',
                          () => quests.refresh(force: true),
                          danger: true,
                        ),
                      ),
                    if (index == 0)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: margin),
                          child: BoardTools(
                            filter,
                            (v) => setState(() => filter = v),
                            data.canShuffle ? shuffle : null,
                          ),
                        ),
                      ),
                    // Keep the daily decks laid out. The inactive board
                    // neither paints nor receives input, focus or animation ticks.
                    if (index == 0)
                      for (final board in Board.values)
                        if ((board == data.board
                                ? items
                                : data.alternateQuests
                                      .where((q) => q.board == board)
                                      .toList())
                            .isNotEmpty)
                          SliverOffstage(
                            key: ValueKey(board),
                            offstage: board != data.board,
                            sliver: TickerMode(
                              enabled: board == data.board,
                              child: ExcludeFocus(
                                excluding: board != data.board,
                                child: QuestDeck(
                                  visible: board == data.board,
                                  key: ValueKey((
                                    data.today,
                                    board == data.board ? filter : 0,
                                  )),
                                  browse: remaining > 0
                                      ? () => library()
                                      : null,
                                  remaining: remaining,
                                  items: board == data.board
                                      ? items
                                      : data.alternateQuests
                                            .where((q) => q.board == board)
                                            .toList(),
                                  onAction: start,
                                  onInvite: invite,
                                  onLeave: leave,
                                ),
                              ),
                            ),
                          ),
                    if (index == 2)
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: margin),
                        sliver: LegacyScreen(data),
                      )
                    else if (index == 1 && items.isNotEmpty)
                      QuestDeck(
                        key: ValueKey((index, data.today)),
                        browse: null,
                        remaining: 0,
                        items: items,
                        onAction: complete,
                        onInvite: invite,
                        onLeave: leave,
                      )
                    else if (index == 1)
                      SliverToBoxAdapter(
                        child: EmptyQuests(
                          'No active quests',
                          'Pick one from the board or join a friend.',
                          'Browse quests',
                          () => select(0),
                          palette: ModePalette.graphite,
                          artwork: 'backpack',
                        ),
                      )
                    else if (items.isEmpty)
                      SliverToBoxAdapter(
                        child: EmptyQuests(
                          filtered
                              ? 'No more ${categories[filter - 1].toLowerCase()} picks'
                              : 'No quests left on the board',
                          filtered
                              ? 'See what else is on the board.'
                              : 'New quests arrive at midnight.',
                          filtered ? 'Show all' : 'Create a quest',
                          () =>
                              filtered ? setState(() => filter = 0) : editor(),
                          palette: data.board.palette,
                          artwork: data.islamic ? 'lantern' : 'chest',
                        ),
                      ),
                    if (index == 0 && remaining > 0 && items.isEmpty)
                      SliverToBoxAdapter(
                        child: Center(
                          child: TextButton.icon(
                            onPressed: library,
                            style: TextButton.styleFrom(
                              minimumSize: const Size(44, 44),
                            ),
                            icon: const Icon(
                              CupertinoIcons.square_grid_2x2,
                              size: 17,
                            ),
                            label: Text(
                              remaining == 1
                                  ? 'Browse 1 quest'
                                  : 'Browse $remaining quests',
                              style: type(15, weight: 600),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (mobile)
            Positioned(
              bottom: safe.bottom + 16,
              left: safe.left + 16,
              right: safe.right + 16,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Tabs(
                    index == 0 ? data.board.index : index + 2,
                    tab,
                    data.activeQuests.length,
                    mobile: true,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
