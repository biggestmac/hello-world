import 'dart:async';
import 'dart:typed_data';
import '../data/quest_photo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/catalog.dart';
import '../data/quest_model.dart';

final questBoxProvider = Provider<Box<QuestModel>>(
  (ref) => Hive.box<QuestModel>('quests'),
);
final questProvider = StateNotifierProvider<QuestNotifier, QuestState>(
  (ref) => QuestNotifier(
    ref.watch(questBoxProvider),
    Hive.box('stats'),
    Hive.box('settings'),
  ),
);

DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
int daysApart(DateTime a, DateTime b) => DateTime.utc(
  a.year,
  a.month,
  a.day,
).difference(DateTime.utc(b.year, b.month, b.day)).inDays;

class QuestState {
  final List<QuestModel> availableQuests,
      activeQuests,
      completedQuests,
      alternateQuests;
  final Map<String, DateTime> finishes;
  final Map<DateTime, String> weeklyHistory;
  final int totalXp, streak;
  final DateTime today;
  final bool canShuffle, saveError;
  final Board board;
  bool get islamic => board == Board.islamic;
  bool get impact => board == Board.impact;
  final Map<String, List<String>> notes;
  QuestState(
    this.availableQuests,
    this.activeQuests,
    this.completedQuests,
    this.finishes,
    this.weeklyHistory,
    this.totalXp,
    this.streak,
    this.today,
    this.canShuffle,
    this.saveError,
    this.board,
    this.notes, [
    this.alternateQuests = const [],
  ]);
  int get rank => ranks.lastIndexWhere((r) => totalXp >= r.$2);
}

class QuestNotifier extends StateNotifier<QuestState> {
  final Box<QuestModel> legacy;
  final Box stats, settings;
  final DateTime Function() clock;
  static const key = 'journal.v2';
  late List<QuestModel> _quests;
  late Map<String, DateTime> _finishes;
  late Map<DateTime, String> _history;
  late int _xp, _streak;
  DateTime? _refresh, _shuffle, _last, _protected;
  DateTime? _dayShuffle;
  Board _board = Board.islamic;
  DateTime? _impactShuffle;
  final _notes = <String, List<String>>{};
  final _offered = <String>{};
  int _revision = 0;

  QuestNotifier(
    this.legacy,
    this.stats,
    this.settings, {
    this.clock = DateTime.now,
  }) : super(
         QuestState(
           [],
           [],
           [],
           {},
           {},
           0,
           0,
           day(clock()),
           false,
           false,
           Board.islamic,
           {},
         ),
       ) {
    final saved = stats.get(key) as Map?;
    final data = saved ?? stats.toMap();
    _quests = saved == null
        ? legacy.values.where((q) => !q.isFailed).toList()
        : List<QuestModel>.from(data['quests']);
    _xp = data['totalXp'] ?? 0;
    _streak = data['streak'] ?? 0;
    // Only regenerate unstarted choices on upgrade, even mid-day. Keep
    // accepted quests, the daily shuffle limit and the entire journal.
    _finishes = Map<String, DateTime>.from(data['finishes'] ?? {});
    final version = data['catalogVersion'];
    _refresh = version == 2 || version == 3 ? data['lastRefresh'] : null;
    _board = data['impact'] == true
        ? Board.impact
        : data['islamic'] == false
        ? Board.everyday
        : Board.islamic;
    _impactShuffle = data['impactShuffle'];
    for (final entry in ((data['notes'] as Map?) ?? {}).entries) {
      _notes[entry.key as String] = List<String>.unmodifiable(entry.value);
    }
    _dayShuffle = data['dayShuffle'];
    if (version == 2 && _refresh != null && day(_refresh!) == day(clock())) {
      _offered.addAll(
        _quests.where((q) => q.islamic && !q.isCompleted).map((q) => q.invite),
      );
      _deal(clock(), Board.everyday, first: true);
    } else {
      _offered.addAll(List<String>.from(data['offered'] ?? []));
    }
    if (data['impactInstalled'] != true &&
        _refresh != null &&
        day(_refresh!) == day(clock())) {
      _deal(clock(), Board.impact, first: true);
    }
    _shuffle = data['lastShuffle'];
    _last = data['lastCompletedDate'];
    _protected = data['protected'];
    _history = Map<DateTime, String>.from(data['weeklyHistory'] ?? {});
    refresh(force: true);
  }

  void setMode(bool islamic) =>
      selectBoard(islamic ? Board.islamic : Board.everyday);
  void selectBoard(Board board) {
    if (board == _board) return;
    _board = board;
    refresh(force: true);
  }

  void _deal(DateTime now, Board board, {bool first = false}) {
    final active = _quests.where((q) => q.isActive).map((q) => q.title).toSet();
    final exclude = _quests
        .where((q) => !q.isCompleted || _finishes[q.id] == day(now))
        .map((q) => q.title)
        .toSet();
    final next = picks(
      now,
      exclude,
      first: first,
      islamic: board == Board.islamic,
      impact: board == Board.impact,
      active: active,
    );
    _quests.removeWhere(
      (q) => !q.isCompleted && !q.isActive && q.board == board,
    );
    _offered.removeWhere((code) => code.startsWith(board.prefix));
    _offered.addAll(next.map((q) => q.invite));
    _quests.addAll(next);
  }

  bool get resting => settings.get('vacationMode', defaultValue: false);
  void protectStreak() {
    _protected = day(clock());
    _publish();
  }

  void refresh({bool force = false}) {
    final now = clock();
    final newDay = _refresh == null || day(_refresh!) != day(now);
    final before = _quests.length;
    _quests.removeWhere(
      (q) => q.isActive && q.expiryTime?.isAfter(now) == false,
    );
    if (newDay) {
      for (final board in Board.values) {
        _deal(now, board, first: _refresh == null);
      }
      _refresh = now;
    }
    final anchor = _protected ?? _last;
    if (!resting &&
        anchor != null &&
        daysApart(now, anchor) > 1 &&
        _streak > 0) {
      _streak = 0;
      force = true;
    }
    if (force || newDay || before != _quests.length) _publish();
  }

  // Revert only the still-current edit. A stale snackbar must never
  // resurrect an expired quest or roll back a newer journal entry.
  bool Function() _boardUndo() {
    final dayEdited = day(clock());
    final revision = _revision + 1;
    final before = List.of(_quests);
    final offered = Set.of(_offered);
    final previous = (_shuffle, _dayShuffle, _impactShuffle);
    final notes = Map.of(_notes);
    return () {
      if (!mounted || revision != _revision || day(clock()) != dayEdited) {
        return false;
      }
      _quests = before;
      _offered
        ..clear()
        ..addAll(offered);
      _shuffle = previous.$1;
      _dayShuffle = previous.$2;
      _impactShuffle = previous.$3;
      _notes
        ..clear()
        ..addAll(notes);
      refresh(force: true);
      return true;
    };
  }

  bool Function()? shuffleQuests() {
    refresh();
    if (!state.canShuffle) return null;
    final undo = _boardUndo();
    final now = clock();
    _deal(now, _board);
    if (state.impact) {
      _impactShuffle = now;
    } else if (state.islamic) {
      _shuffle = now;
    } else {
      _dayShuffle = now;
    }
    _publish();
    return undo;
  }

  bool start(
    QuestModel quest, {
    bool external = false,
    List<String> plan = const [],
  }) {
    if (quest.impact &&
        (plan.length != 2 || plan.any((e) => e.trim().isEmpty))) {
      return false;
    }
    refresh();
    if (!external && !state.availableQuests.contains(quest)) return false;
    // A quest instance ID is the durable idempotency key. A deliberate
    // repeat from the library has a new ID, a replay of an old action does not.
    if (_finishes.containsKey(quest.id) ||
        quest.isCompleted ||
        quest.isActive ||
        state.activeQuests.any(
          (q) => q.id == quest.id || q.invite == quest.invite,
        )) {
      return false;
    }
    _quests.removeWhere((q) => !q.isCompleted && q.invite == quest.invite);
    if (quest.impact) _notes[quest.id] = List.unmodifiable(plan);
    _quests.add(quest.copyWith(acceptedAt: clock()));
    _publish();
    return true;
  }

  final _savingPhotos = <String>{};
  LazyBox<Uint8List> get photos => Hive.lazyBox<Uint8List>(photoBoxName);

  // Save the photo before changing the journal. A failed write, duplicate tap
  // or expiry while the picker is open must never award a completion.
  Future<bool> completeQuest(
    QuestModel quest, {
    required QuestPhoto photo,
    List<String> reflection = const [],
  }) async {
    refresh();
    if (quest.impact &&
        (reflection.length != 2 || reflection.any((e) => e.trim().isEmpty))) {
      return false;
    }
    if (_finishes.containsKey(quest.id) ||
        !state.activeQuests.contains(quest) ||
        !_savingPhotos.add(quest.id)) {
      return false;
    }
    try {
      // Hive passes the buffer directly to IndexedDB. Dart's read-only
      // view wraps it in an object that the browser cannot clone.
      await photos.put(quest.id, Uint8List.fromList(photo.bytes));
      if (!mounted) return false;
      refresh();
      if (!state.activeQuests.contains(quest)) {
        await photos.delete(quest.id);
        return false;
      }
      final today = day(clock());
      if (quest.impact) {
        _notes[quest.id] = List.unmodifiable([
          ..._notes[quest.id]!,
          ...reflection,
        ]);
      }
      _quests.remove(quest);
      _quests.add(quest.copyWith(isCompleted: true));
      _finishes[quest.id] = today;
      _xp += quest.xpReward;
      if (_last == null || day(_last!) != today) _streak++;
      _last = today;
      _protected = null;
      _history[today] = 'completed';
      _publish();
      return true;
    } finally {
      _savingPhotos.remove(quest.id);
    }
  }

  bool Function()? leave(QuestModel quest) {
    refresh();
    if (!state.activeQuests.contains(quest)) return null;
    final undo = _boardUndo();
    final index = _quests.indexOf(quest);
    _quests.removeAt(index);
    _notes.remove(quest.id);
    if (quest.suggested &&
        _offered.contains(quest.invite) &&
        day(quest.createdAt) == day(clock())) {
      _quests.insert(
        index,
        QuestModel(
          id: quest.id,
          title: quest.title,
          description: quest.description,
          category: quest.category,
          service: quest.service,
          tier: quest.tier,
          createdAt: quest.createdAt,
        ),
      );
    }
    _publish();
    return undo;
  }

  // A single Hive record commits quest changes, rewards and streak together.
  // The original boxes remain intact until an explicit reset.
  void _publish({bool error = false}) {
    final lastShuffle = switch (_board) {
      Board.impact => _impactShuffle,
      Board.islamic => _shuffle,
      Board.everyday => _dayShuffle,
    };
    state = QuestState(
      _quests
          .where((q) => !q.isCompleted && !q.isActive && q.board == _board)
          .toList(),
      _quests.where((q) => q.isActive).toList(),
      _quests.reversed.where((q) => q.isCompleted).toList(),
      Map.unmodifiable(_finishes),
      Map.unmodifiable(_history),
      _xp,
      _streak,
      day(clock()),
      lastShuffle == null || day(lastShuffle) != day(clock()),
      error,
      _board,
      Map.unmodifiable(_notes),
      _quests
          .where((q) => !q.isCompleted && !q.isActive && q.board != _board)
          .toList(),
    );
    if (!error) unawaited(_persist(++_revision));
  }

  Future<void> _persist(int revision) async {
    try {
      await stats.put(key, {
        'catalogVersion': 3,
        'islamic': state.islamic,
        'impact': state.impact,
        'impactInstalled': true,
        'impactShuffle': _impactShuffle,
        'notes': Map<String, List<String>>.of(_notes),
        'dayShuffle': _dayShuffle,
        'offered': _offered.toList(),
        'quests': List.of(_quests),
        'totalXp': _xp,
        'streak': _streak,
        'lastRefresh': _refresh,
        'lastShuffle': _shuffle,
        'lastCompletedDate': _last,
        'protected': _protected,
        'weeklyHistory': Map.of(_history),
        'finishes': Map.of(_finishes),
      });
    } catch (_) {
      if (mounted && revision == _revision) _publish(error: true);
    }
  }

  Future<void> wipeAllData() async {
    await photos.clear();
    await legacy.clear();
    await stats.clear();
    _quests = [];
    _finishes = {};
    _history = {};
    _xp = 0;
    _streak = 0;
    _offered.clear();
    _board = Board.islamic;
    _impactShuffle = null;
    _notes.clear();
    _refresh = _shuffle = _dayShuffle = _last = _protected = null;
    refresh();
  }
}
