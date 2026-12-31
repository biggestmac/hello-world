import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:sidequest/src/features/quests/data/quest_photo.dart';
import 'package:sidequest/src/shared/widgets/command_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sidequest/src/features/quests/presentation/screens/quest_card.dart';
import 'package:sidequest/src/features/settings/logic/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sidequest/main.dart';
import 'package:sidequest/src/shared/widgets/celebration.dart';
import 'package:sidequest/src/shared/widgets/sky_light.dart';
import 'package:sidequest/src/shared/widgets/scenery.dart';
import 'package:sidequest/src/shared/widgets/mode_palette.dart';
import 'package:sidequest/src/shared/widgets/illustration.dart';
import 'package:sidequest/src/features/quests/data/catalog.dart';
import 'package:sidequest/src/features/quests/data/quest_model.dart';
import 'package:sidequest/src/features/quests/logic/quest_provider.dart';

class _Picker extends QuestPhotoPicker {
  _Picker(this.results);
  final List<QuestPhoto?> results;
  @override
  Future<QuestPhoto?> pick(String questId, ImageSource source) async =>
      results.removeAt(0);
}

void main() {
  late QuestPhoto proof;
  late Directory dir;
  late DateTime now;
  late Box<QuestModel> legacy;
  late Box stats, settings;
  QuestNotifier launch() =>
      QuestNotifier(legacy, stats, settings, clock: () => now);
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final family in ['DMSans', 'Manrope']) {
      final loader = FontLoader(family)
        ..addFont(rootBundle.load('assets/$family.ttf'));
      await loader.load();
    }
    Hive.registerAdapter(QuestModelAdapter());
    proof = await QuestPhoto.fromFile(XFile('assets/ui/mark.webp'));
  });
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('sq-test');
    Hive.init(dir.path);
    await Hive.openLazyBox<Uint8List>(photoBoxName);
    legacy = await Hive.openBox<QuestModel>('quests');
    stats = await Hive.openBox('stats');
    settings = await Hive.openBox('settings');
    now = DateTime(2026, 5, 30, 19);
  });
  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });
  test(
    'Upgrade keeps active quests and history through midnight and restart',
    () async {
      await legacy.add(suggestion(0, now).copyWith(acceptedAt: now));
      await legacy.add(
        suggestion(1, now).copyWith(isCompleted: true, acceptedAt: now),
      );
      await stats.putAll({
        'totalXp': 10,
        'lastRefresh': now,
        'streak': 1,
        'lastCompletedDate': now,
      });
      now = DateTime(2026, 5, 31, 7);
      final app = launch();
      expect(app.state.availableQuests.length, 6);
      expect(app.state.completedQuests.length, 1);
      final q = app.state.activeQuests.single;
      expect(await app.completeQuest(q, photo: proof), true);
      expect(await app.completeQuest(q, photo: proof), false);
      await stats.close();
      stats = await Hive.openBox('stats');
      final restored = launch();
      expect(restored.state.totalXp, 20);
      expect(restored.state.completedQuests.length, 2);
      expect(restored.state.streak, 2);
      expect(restored.state.activeQuests, isEmpty);
      await restored.wipeAllData();
      expect(launch().state.totalXp, 0);
      expect(legacy.isEmpty, true);
    },
  );
  test(
    'Board undo restores shuffle allowance and never overwrites a newer edit',
    () async {
      final app = launch();
      final old = app.state.availableQuests;
      final restore = app.shuffleQuests()!;
      expect(app.state.canShuffle, isFalse);
      expect(restore(), isTrue);
      expect(app.state.availableQuests, old);
      expect(app.state.canShuffle, isTrue);
      expect(restore(), isFalse);
      expect(app.start(old.first), isTrue);
      final q = app.state.activeQuests.single;
      final undo = app.leave(q)!;
      expect(undo(), isTrue);
      expect(app.state.activeQuests.single.acceptedAt, q.acceptedAt);
      final stale = app.shuffleQuests()!;
      expect(await app.completeQuest(q, photo: proof), isTrue);
      expect(stale(), isFalse);
      expect(launch().start(old.first, external: true), isFalse);
      expect(launch().state.totalXp, q.xpReward);
    },
  );

  test(
    'The proof must decode and the saved copy contains fresh image data',
    () async {
      for (final data in [
        Uint8List(0),
        Uint8List.fromList([0xff, 0xd8, 0xff, ...List.filled(35, 0)]),
        Uint8List.fromList(
          '<svg><text>not a photograph</text></svg>'.codeUnits,
        ),
        Uint8List(QuestPhoto.maxBytes + 1),
      ]) {
        await expectLater(
          QuestPhoto.fromFile(
            XFile.fromData(data, name: 'file.jpg', mimeType: 'image/jpeg'),
          ),
          throwsA(isA<PhotoProblem>()),
        );
      }
      expect(proof.bytes.take(4), [137, 80, 78, 71]);
      expect(() => proof.bytes.first = 0, throwsUnsupportedError);
    },
  );

  test(
    'Double submit stores one photo, survives restart and clears on reset',
    () async {
      final app = launch();
      final q = parseInvite('SQ1-1', now)!;
      app.start(q, external: true);
      final active = app.state.activeQuests.single;
      final submitted = app.completeQuest(active, photo: proof);
      expect(await app.completeQuest(active, photo: proof), isFalse);
      expect(await submitted, isTrue);
      expect(app.state.totalXp, active.xpReward);
      expect(app.photos.keys.toList(), [active.id]);
      await app.photos.close();
      await Hive.openLazyBox<Uint8List>(photoBoxName);
      final restored = launch();
      expect(await restored.photos.get(active.id), proof.bytes);
      expect(restored.state.completedQuests.single.invite, active.invite);
      await restored.wipeAllData();
      expect(restored.photos.isEmpty, isTrue);
    },
  );

  test('Storage failure leaves the quest and rewards unchanged', () async {
    final app = launch();
    app.start(app.state.availableQuests.first);
    final q = app.state.activeQuests.single;
    await app.photos.close();
    await expectLater(
      app.completeQuest(q, photo: proof),
      throwsA(isA<HiveError>()),
    );
    expect(app.state.totalXp, 0);
    expect(app.state.activeQuests, [q]);
    await Hive.openLazyBox<Uint8List>(photoBoxName);
    expect(await app.completeQuest(q, photo: proof), isTrue);
  });

  test(
    'Quest expiring during photo save has no reward or leftover attachment',
    () async {
      final app = launch();
      app.start(app.state.availableQuests.first);
      final q = app.state.activeQuests.single;
      final pending = app.completeQuest(q, photo: proof);
      now = now.add(const Duration(days: 1));
      expect(await pending, isFalse);
      expect(app.state.totalXp, 0);
      expect(app.photos.isEmpty, isTrue);
    },
  );

  test('Submenu aim only defers a pointer going toward the panel', () {
    const panel = Rect.fromLTRB(300, 0, 600, 360);
    const origin = Offset(120, 100);
    expect(towardSubmenu(origin, const Offset(200, 173), panel), isTrue);
    expect(towardSubmenu(origin, const Offset(190, 78), panel), isTrue);
    expect(towardSubmenu(origin, const Offset(130, 170), panel), isFalse);
    expect(towardSubmenu(origin, const Offset(119, 100), panel), isFalse);
  });

  test(
    'Shuffle and expiry respect local midnight and a full 24 hours',
    () async {
      final app = launch();
      final first = app.state.availableQuests;
      app.start(first.first);
      app.shuffleQuests();
      expect(
        app.state.availableQuests
            .map((q) => q.title)
            .toSet()
            .intersection(first.map((q) => q.title).toSet()),
        isEmpty,
      );
      final second = app.state.availableQuests;
      app.shuffleQuests();
      expect(app.state.availableQuests, second);
      for (final q in second) {
        app.start(q);
      }
      final restart = launch();
      expect(restart.state.canShuffle, false);
      expect(restart.state.availableQuests, isEmpty);
      now = now.add(const Duration(hours: 23));
      restart.refresh();
      expect(restart.state.availableQuests.length, 6);
      expect(restart.state.activeQuests.length, 7);
      expect(restart.state.canShuffle, true);
      now = now.add(const Duration(hours: 1));
      expect(
        await restart.completeQuest(
          restart.state.activeQuests.first,
          photo: proof,
        ),
        false,
      );
      expect(restart.state.activeQuests, isEmpty);
    },
  );
  test('Rest protects the streak and missing a later day resets it', () async {
    final app = launch();
    Future<void> finish() async {
      app.start(app.state.availableQuests.first);
      await app.completeQuest(app.state.activeQuests.single, photo: proof);
    }

    await finish();
    await finish();
    expect(app.state.streak, 1);
    await settings.put('vacationMode', true);
    now = now.add(const Duration(days: 8));
    app.refresh();
    app.protectStreak();
    await settings.put('vacationMode', false);
    await finish();
    expect(app.state.streak, 2);
    now = now.add(const Duration(days: 2));
    app.refresh();
    expect(app.state.streak, 0);
  });
  test('Invites round trip, reject invalid data and cannot start twice', () {
    final app = launch();
    final custom = suggestion(1, now).copyWith(title: 'Watch the sun rise ☀');
    for (final q in [suggestion(0, now), custom]) {
      final joined = parseInvite('https://example.org/#join=${q.invite}', now)!;
      expect(joined.title, q.title);
      expect(joined.xpReward, q.xpReward);
      expect(app.start(joined, external: true), true);
      expect(app.start(q, external: true), false);
    }
    for (final invalid in ['SQ1-99', 'SQC-123', 'SQC-%%%', 'SQC-e30=']) {
      expect(parseInvite(invalid, now), isNull);
    }
  });

  test(
    'Each new daily prompt has a stable invite and previous codes still work',
    () {
      expect(catalog, hasLength(36));
      for (var i = 0; i < catalog.length; i++) {
        final pick = suggestion(i, now);
        expect(pick.invite, 'SQ2-$i');
        final shared = parseInvite(pick.invite, now)!;
        expect(shared.title, pick.title);
        expect(shared.group, pick.group);
        expect(shared.topic, pick.topic);
        expect(shared.art, pick.art);
        expect(shared.xpReward, pick.xpReward);
        expect(parseInvite('SQ1-$i', now)!.invite, 'SQ1-$i');
      }
      expect(parseInvite('SQ1-0', now)!.title, 'Photo safari');
      expect(parseInvite('SQ2-0', now)!.title, 'One ayah');
      expect(parseInvite('SQ2-36', now), isNull);
      expect(parseInvite('SQ2--1', now), isNull);
    },
  );

  test(
    'A same-day upgrade replaces only unstarted choices and keeps progress',
    () async {
      final old = parseInvite('SQ1-0', now)!;
      final active = parseInvite('SQ1-1', now)!.copyWith(acceptedAt: now);
      final done = parseInvite('SQ1-2', now)!.copyWith(isCompleted: true);
      await stats.put(QuestNotifier.key, {
        'quests': [old, active, done],
        'lastRefresh': now,
        'totalXp': 25,
        'streak': 2,
        'lastShuffle': now,
        'lastCompletedDate': now,
        'finishes': {done.id: day(now)},
      });
      final app = launch();
      expect(app.state.availableQuests.length, 6);
      expect(app.state.availableQuests.first.invite, 'SQ2-0');
      expect(app.state.activeQuests.single.id, active.id);
      expect(app.state.completedQuests.single.id, done.id);
      expect(app.state.streak, 2);
      expect(app.state.totalXp, 25);
      expect(app.state.canShuffle, isFalse);
      app.start(app.state.availableQuests.first);
      final restored = launch();
      expect(restored.state.availableQuests.length, 5);
      expect(restored.state.activeQuests.length, 2);
      restored.leave(restored.state.activeQuests.first);
      expect(
        restored.state.availableQuests.every(
          (q) => q.invite.startsWith('SQ2-'),
        ),
        isTrue,
      );
    },
  );

  test(
    'Two independent daily boards share active quests, history and XP',
    () async {
      final app = launch();
      final islamic = app.state.availableQuests;
      expect(app.start(islamic.first), isTrue);
      app.setMode(false);
      final daily = app.state.availableQuests;
      expect(daily, hasLength(6));
      expect(daily.first.title, 'Tiny landmarks');
      expect(daily.every((q) => q.invite.startsWith('SQ1-')), isTrue);
      expect(app.start(daily.first), isTrue);
      app.shuffleQuests();
      final restart = launch();
      expect(restart.state.islamic, isFalse);
      expect(restart.state.canShuffle, isFalse);
      expect(restart.state.activeQuests, hasLength(2));
      restart.setMode(true);
      expect(
        restart.state.availableQuests.map((q) => q.id),
        islamic.skip(1).map((q) => q.id),
      );
      expect(restart.state.canShuffle, isTrue);
      restart.shuffleQuests();
      expect(restart.state.canShuffle, isFalse);
      expect(
        await restart.completeQuest(
          restart.state.activeQuests.last,
          photo: proof,
        ),
        isTrue,
      );
      expect(restart.state.totalXp, 10);
      restart.setMode(false);
      expect(restart.state.completedQuests.single.title, daily.first.title);
      now = now.add(const Duration(days: 1));
      restart.refresh();
      expect(restart.state.canShuffle, isTrue);
      expect(restart.state.availableQuests, hasLength(6));
      restart.setMode(true);
      expect(restart.state.canShuffle, isTrue);
      expect(restart.state.availableQuests, hasLength(6));
      await stats.put('reader.last', '2:255');
      await restart.wipeAllData();
      expect(stats.containsKey('reader.last'), isFalse);
    },
  );
  test('1.4 upgrade preserves picks, shuffle and completed quests', () async {
    final picks = [suggestion(2, now), suggestion(3, now)];
    final done = suggestion(0, now).copyWith(isCompleted: true);
    await stats.put(QuestNotifier.key, {
      'catalogVersion': 2,
      'quests': [...picks, done],
      'lastRefresh': now,
      'lastShuffle': now,
      'finishes': {done.id: day(now)},
    });
    final app = launch();
    expect(app.state.availableQuests.map((q) => q.id), picks.map((q) => q.id));
    expect(app.state.canShuffle, isFalse);
    app.setMode(false);
    expect(app.state.canShuffle, isTrue);
    expect(app.state.availableQuests, hasLength(6));
    final extra = parseInvite('SQ1-45', now)!;
    app.start(extra, external: true);
    app.leave(app.state.activeQuests.single);
    expect(app.state.availableQuests, hasLength(6));
  });

  test('Everyday library codes and art survive a round trip', () {
    expect(everyday, hasLength(48));
    for (var i = 0; i < everyday.length; i++) {
      final quest = suggestion(i, now, islamic: false);
      expect(quest.invite, 'SQ1-$i');
      expect(parseInvite(quest.invite, now)!.art, quest.art);
      expect(quest.topic, isNotEmpty);
    }
    expect(parseInvite('SQ1-48', now), isNull);
  });

  test(
    'Impact plans persist without a deadline and require reflection',
    () async {
      final app = launch();
      app.selectBoard(Board.impact);
      expect(app.state.availableQuests, hasLength(6));
      final q = app.state.availableQuests.first;
      expect(app.start(q), isFalse);
      const plan = ['Garden needs care', 'Check each week'];
      expect(app.start(q, plan: plan), isTrue);
      final undo = app.leave(app.state.activeQuests.single);
      expect(app.state.notes, isEmpty);
      expect(undo!(), isTrue);
      app.shuffleQuests();
      expect(app.state.canShuffle, isFalse);
      app.setMode(false);
      expect(app.state.canShuffle, isTrue);
      app.selectBoard(Board.impact);
      expect(app.state.canShuffle, isFalse);
      await stats.flush();
      app.dispose();
      await stats.close();
      stats = await Hive.openBox('stats');
      now = now.add(const Duration(days: 10));
      final restored = launch();
      expect(restored.state.impact, isTrue);
      expect(restored.state.notes[q.id], plan);
      final active = restored.state.activeQuests.single;
      expect(active.expiryTime, isNull);
      expect(await restored.completeQuest(active, photo: proof), isFalse);
      expect(
        await restored.completeQuest(
          active,
          photo: proof,
          reflection: ['New leaves', 'Learned patience'],
        ),
        isTrue,
      );
      expect(launch().state.notes[q.id], hasLength(4));
      expect(launch().state.completedQuests.single.service, services.first);
      await restored.wipeAllData();
      expect(launch().state.notes, isEmpty);
    },
  );
  test('Impact codes preserve service but never carry private notes', () {
    for (int i = 0; i < impactCatalog.length; i++) {
      final q = suggestion(i, now, impact: true);
      expect(q.invite, 'SQ3-$i');
      expect(parseInvite(q.invite, now)!.service, q.service);
      expect(q.group, categories[i % 2]);
    }
    final custom = QuestModel(
      id: 'id',
      title: 'Library',
      description: 'Give books',
      tier: 1,
      createdAt: now,
      category: 'Together',
      service: services[2],
    );
    expect(parseInvite(custom.invite, now)!.invite, custom.invite);
    expect(parseInvite('SQ3-18', now), isNull);
    expect(parseInvite('SQI-broken', now), isNull);
  });
  group('App screens', () {
    setUp(() async {
      await stats.close();
      await settings.close();
      stats = await Hive.openBox('stats', bytes: Uint8List(0));
      settings = await Hive.openBox('settings', bytes: Uint8List(0));
    });

    testWidgets('A swipe interrupts the deck entrance and each sky settles', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Everyday'));
      await tester.pump();
      final deck = find.byType(QuestCard).hitTestable();
      final entryY = tester.getCenter(deck).dy;
      await tester.pump(const Duration(milliseconds: 130));
      expect(tester.getCenter(deck).dy, lessThan(entryY - 8));
      final first = tester.widget<QuestCard>(deck).quest.id;
      await tester.drag(find.byType(PageView), const Offset(-270, 0));
      await tester.pumpAndSettle();
      expect(tester.widget<QuestCard>(deck).quest.id, isNot(first));
      await tester.tap(find.text('Impact'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Islamic'));
      await tester.pumpAndSettle();
      expect(find.byType(SkyLight), findsOneWidget);
      expect(find.text('Read Qur’an'), findsOneWidget);
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Utility tabs stay neutral from every mode', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final platform = tester.platformDispatcher;
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
      await tester.pumpAndSettle();
      final sky = find.byType(Scenery);
      for (final (label, palette) in [
        ('Everyday', ModePalette.summit),
        ('Impact', ModePalette.violet),
        ('Islamic', ModePalette.north),
      ]) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(tester.widget<Scenery>(sky).palette, palette);
        final art = tester.widgetList<Illustration>(find.byType(Illustration));
        expect(art, isNotEmpty);
        expect(art.map((item) => item.palette).toSet(), {palette});
        for (final tab in ['Active', 'Progress']) {
          await tester.tap(find.text(tab));
          await tester.pumpAndSettle();
          expect(tester.widget<Scenery>(sky).palette, ModePalette.graphite);
          final icons = tester.widgetList<Illustration>(
            find.byType(Illustration),
          );
          expect(icons.map((item) => item.palette).toSet(), {
            ModePalette.graphite,
          });
          expect(find.byType(SkyLight), findsNothing);
          final colors = Theme.of(tester.element(sky)).colorScheme;
          expect(
            colors.primary,
            colors.brightness == Brightness.dark
                ? ModePalette.graphite.light
                : ModePalette.graphite.accent,
          );
        }
      }
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Impact plan, action, evidence and journal', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            photoPickerProvider.overrideWithValue(_Picker([proof])),
          ],
          child: const SidequestApp(),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(String label) async {
        final f = find.text(label).last;
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      Future<void> write(String a, String b) async {
        await tester.enterText(find.byType(TextField).first, a);
        await tester.enterText(find.byType(TextField).last, b);
        await tester.pumpAndSettle();
      }

      await tap('Impact');
      await tap('Plan quest');
      await tap('Start quest');
      expect(find.text('Add both the need and your plan.'), findsOneWidget);
      await write('Garden', 'Water plants');
      await tap('Start quest');
      await tap('Add photo');
      await tap('Choose photo');
      final preview = find.byWidgetPredicate(
        (widget) =>
            widget is Image && widget.semanticLabel == 'Photo for Plant rescue',
      );
      expect(preview, findsOneWidget);
      expect(
        find.ancestor(of: preview, matching: find.byType(ColorFiltered)),
        findsNothing,
      );
      await write('New leaves', 'Learned patience');
      await tap('Complete quest');
      for (
        int i = 0;
        i < 50 && find.text('Photo journal').evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pumpAndSettle();
      expect(find.text('Photo journal'), findsOneWidget);
      await tap('Plant rescue');
      await tap('Impact notes');
      expect(find.text('Learned patience'), findsOneWidget);
      expect(find.text('Water plants'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      // Drain any lazy thumbnail reads before leaving the fake async zone.
      bool closed = false;
      Hive.close().then((_) => closed = true);
      for (int i = 0; i < 100 && !closed; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      expect(closed, isTrue);
    });
    testWidgets(
      'Browse Together and start a friend quest outside the six daily picks',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
        await tester.pumpAndSettle();
        Future<void> tap(String label) async {
          await tester.tap(find.text(label).hitTestable().last);
          await tester.pumpAndSettle();
        }

        await tap('Everyday');
        expect(find.text('Tiny landmarks'), findsOneWidget);
        expect(find.text('Read Qur’an'), findsNothing);
        await tap('Browse 48 quests');
        await tap('Together');
        await tester.enterText(find.byType(TextField), 'bingo');
        await tester.pumpAndSettle();
        await tap('Photo bingo');
        await tap('Start quest');
        await tap('Active');
        expect(find.text('Photo bingo').hitTestable(), findsOneWidget);
        await tap('Islamic');
        expect(find.text('Read Qur’an'), findsOneWidget);
      },
    );

    testWidgets(
      'Surprise shows a matching card without starting it and respects reduced motion',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
        await tester.pumpAndSettle();
        Future<void> tap(String text) async {
          await tester.tap(find.text(text).hitTestable().first);
          await tester.pumpAndSettle();
        }

        await tap('Everyday');
        await tap('Together');
        await tap('Surprise me');
        expect(find.text('Quest details'), findsOneWidget);
        expect(find.textContaining('Together  ·'), findsOneWidget);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        await tap('Active');
        expect(find.text('No active quests'), findsOneWidget);
      },
    );

    testWidgets('Dhikr counts are separate, persist, and never award XP', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
      await tester.pumpAndSettle();
      Future<void> tap(String text) async {
        await tester.tap(find.text(text).hitTestable().last);
        await tester.pumpAndSettle();
      }

      expect(find.text('Assalamu alaykum'), findsOneWidget);
      await tap('Dhikr counter');
      await tap('Tap to count');
      await tap('Tap to count');
      expect(find.text('2'), findsOneWidget);
      await tap('Undo');
      expect(find.text('1'), findsOneWidget);
      await tap('SubhanAllah');
      await tap('Alhamdulillah');
      expect(find.text('0'), findsOneWidget);
      await tap('Tap to count');
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tap('Dhikr counter');
      expect(find.text('1'), findsOneWidget);
      expect(find.text('All praise is due to Allah'), findsOneWidget);
      await tap('Reset');
      await tap('Undo reset');
      expect(find.text('1'), findsOneWidget);
      await tap('Reset');
      expect(find.text('0'), findsOneWidget);
      final counts = stats.get('dhikr.v1');
      expect(counts['SubhanAllah'], 1);
      expect(counts['Alhamdulillah'], 0);
      expect(stats.get(QuestNotifier.key)['totalXp'], 0);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Create and share a custom quest, then join by code', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 870);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
      await tester.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap(find.byTooltip('New quest'));
      await tap(find.text('Create and start'));
      expect(find.text('Give your quest a name.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Beach volleyball');
      await tap(find.text('Together').last);
      await tap(find.text('Create and start'));
      expect(find.text('Beach volleyball'), findsOneWidget);
      await tap(find.byTooltip('Invite a friend'));
      expect(find.text('Invite a friend'), findsOneWidget);
      await tap(find.byTooltip('Close'));
      await tap(find.byTooltip('New quest'));
      await tap(find.text('Join with code'));
      await tester.enterText(find.byType(TextField), 'SQ1-1');
      await tester.pumpAndSettle();
      await tap(find.text('Join quest'));
      expect(find.text('Song swap').hitTestable(), findsOneWidget);
      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(find.text('Beach volleyball').hitTestable(), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
    testWidgets('Keyboard commands, quick navigation and invite autofill', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
      await tester.pumpAndSettle();
      Future<void> open(LogicalKeyboardKey modifier) async {
        await tester.sendKeyDownEvent(modifier);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
        await tester.sendKeyUpEvent(modifier);
        await tester.pumpAndSettle();
        expect(find.byType(CommandMenu), findsOneWidget);
      }

      await open(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await tester.pumpAndSettle();
      expect(find.text('No active quests'), findsOneWidget);
      await open(LogicalKeyboardKey.metaLeft);
      await tester.enterText(find.byType(TextField), 'join');
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).autofillHints,
        contains(AutofillHints.oneTimeCode),
      );
      await tester.dragFrom(
        tester.getTopRight(find.byType(BottomSheet)).scale(0.5, 1) +
            const Offset(0, 16),
        const Offset(0, 500),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      'Double tap cannot start the next card, shuffle undo restores the board',
      (tester) async {
        await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Shuffle'));
        await tester.pumpAndSettle();
        expect(find.text('Shuffled'), findsOneWidget);
        await tester.tap(find.text('Undo'));
        await tester.pumpAndSettle();
        expect(find.text('One ayah'), findsOneWidget);
        await Scrollable.ensureVisible(
          tester.element(find.text("Start quest")),
          alignment: .5,
        );
        await tester.pumpAndSettle();
        final target = tester.getCenter(find.text('Start quest'));
        await tester.tapAt(target);
        await tester.pump(const Duration(milliseconds: 65));
        await tester.tapAt(target);
        await tester.pumpAndSettle();
        expect(
          (stats.get(QuestNotifier.key)['quests'] as List).where(
            (q) => q.isActive,
          ),
          hasLength(1),
        );
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets(
      'Reset countdown can be undone and closing settings cancels it',
      (tester) async {
        await stats.put('dhikr.v1', {'SubhanAllah': 4});
        await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        Future<void> press(String label) async {
          final button = find.text(label);
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          await tester.tap(button);
          await tester.pumpAndSettle();
        }

        await press('Reset progress');
        await press('Undo');
        await tester.pump(const Duration(seconds: 11));
        expect(stats.get('dhikr.v1')['SubhanAllah'], 4);
        await press('Reset progress');
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 11));
        expect(stats.get('dhikr.v1')['SubhanAllah'], 4);
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets(
      'Compact boards keep the action and browse link above the tab bar',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        for (final size in [
          const Size(320, 720),
          const Size(375, 667),
          const Size(390, 844),
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
          await tester.pumpAndSettle();
          expect(
            find.textContaining('Browse').hitTestable(),
            findsOneWidget,
            reason: 'Browse at $size',
          );
          expect(
            find.text('Start quest').hitTestable(),
            findsOneWidget,
            reason: 'Start at $size',
          );
        }
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets('Shuffle Undo clears after its recovery window', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shuffle'));
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsOneWidget);
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsNothing);
      expect(find.text('Shuffled'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Swipes, arrows and filters browse without starting a quest', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
      await tester.pumpAndSettle();
      String current() => tester
          .widget<QuestCard>(find.byType(QuestCard).hitTestable())
          .quest
          .title;
      expect(current(), 'One ayah');
      await tester.drag(find.byType(PageView), const Offset(-280, 0));
      await tester.pumpAndSettle();
      expect(current(), 'Share some dates');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(current(), 'A moment of dhikr');
      await tester.tap(find.byTooltip('Previous quest'));
      await tester.pumpAndSettle();
      expect(current(), 'Share some dates');
      await tester.tap(find.text('Together').first);
      await tester.pumpAndSettle();
      expect(current(), 'Share some dates');
      await tester.tap(find.byTooltip('Next quest'));
      await tester.pumpAndSettle();
      expect(current(), 'Walk to the masjid');
      await tester.tap(find.text('Active'));
      await tester.pumpAndSettle();
      expect(find.text('No active quests'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
    testWidgets(
      'Starting the last filtered card keeps the remaining cards reachable',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Together').first);
        await tester.pumpAndSettle();
        for (var i = 0; i < 2; i++) {
          await tester.tap(find.byTooltip('Next quest'));
          await tester.pumpAndSettle();
        }
        expect(find.text('Tea with family').hitTestable(), findsOneWidget);
        await tester.tap(find.text('Start quest').hitTestable());
        await tester.pumpAndSettle();
        expect(find.text('Walk to the masjid').hitTestable(), findsOneWidget);
        await tester.tap(find.text('Active'));
        await tester.pumpAndSettle();
        expect(find.text('Tea with family').hitTestable(), findsOneWidget);
        await tester.tap(find.byTooltip('Leave quest'));
        await tester.pumpAndSettle();
        expect(find.text('No active quests'), findsOneWidget);
        await tester.tap(find.text('Undo'));
        await tester.pumpAndSettle();
        expect(find.text('Tea with family').hitTestable(), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets(
      'Wide deck keeps one action in focus and wraps through every daily pick',
      (tester) async {
        tester.view.physicalSize = const Size(1360, 768);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
        await tester.pumpAndSettle();
        String focused() => tester
            .widget<QuestCard>(find.byType(QuestCard).hitTestable())
            .quest
            .title;
        expect(find.byType(QuestCard), findsNWidgets(3));
        expect(find.text('Start quest').hitTestable(), findsOneWidget);
        expect(focused(), 'One ayah');
        await tester.tapAt(tester.getCenter(find.text('Share some dates')));
        await tester.pumpAndSettle();
        expect(focused(), 'Share some dates');
        for (var i = 2; i <= 6; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await tester.pumpAndSettle();
          expect(focused(), catalog[i % 6].$1);
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
        expect(focused(), 'Tea with family');
        await tester.tap(find.text('Start quest').hitTestable());
        await tester.pumpAndSettle();
        expect(focused(), 'Quiet sadaqah');
        expect(find.text('Tea with family'), findsNothing);
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets(
      'Finger tracks across the tab bar without opening intermediate screens',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
        await tester.pumpAndSettle();
        final drag = await tester.startGesture(
          tester.getCenter(find.text('Islamic')),
        );
        await drag.moveBy(const Offset(28, 0));
        await tester.pump();
        await drag.moveTo(tester.getCenter(find.text('Active')));
        await tester.pump();
        expect(find.text('Read Qur’an'), findsOneWidget);
        expect(find.text('No active quests'), findsNothing);
        await drag.moveTo(tester.getCenter(find.text('Progress')));
        await drag.up();
        await tester.pumpAndSettle();
        expect(find.text('Your progress'), findsOneWidget);
        await tester.dragFrom(
          tester.getCenter(find.text('Progress')),
          const Offset(-265, 0),
        );
        await tester.pumpAndSettle();
        expect(find.text('Surprise me'), findsOneWidget);
        expect(find.text('Tiny landmarks').hitTestable(), findsOneWidget);
      },
    );

    testWidgets(
      'Glass defaults to 90%, persists and keeps the preference when off',
      (tester) async {
        await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        expect(find.text('90%'), findsOneWidget);
        await tester.tap(find.byType(Slider));
        await tester.pumpAndSettle();
        expect(SettingsNotifier(settings).state.glass, .5);
        await tester.tap(find.text('Reduce transparency'));
        await tester.pumpAndSettle();
        expect(SettingsNotifier(settings).state.glass, 0);
        expect(find.text('Off'), findsOneWidget);
        await tester.tap(find.text('Reduce transparency'));
        await tester.pumpAndSettle();
        expect(SettingsNotifier(settings).state.glass, .5);
        await tester.pumpWidget(const SizedBox());
      },
    );

    test('Each mode keeps one accessible ramp in Active', () {
      final app = launch();
      final actions = <Color>{};
      for (final board in Board.values) {
        app.selectBoard(board);
        final picks = app.state.availableQuests;
        final tones = picks.map(questColors).toList();
        expect(tones.map((c) => c.day).toSet(), hasLength(6));
        expect(tones.map((c) => c.night).toSet(), hasLength(6));
        expect(tones.map((c) => c.accent).toSet(), hasLength(1));
        actions.add(tones.first.accent);
        for (final color in tones) {
          expect(
            1.05 / (color.accent.computeLuminance() + .05),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            (color.light.computeLuminance() + .05) /
                (color.night.computeLuminance() + .05),
            greaterThanOrEqualTo(4.5),
          );
        }
        app.start(
          picks.last,
          plan: board == Board.impact ? ['Need', 'Plan'] : [],
        );
        expect(
          questColors(
            app.state.activeQuests.lastWhere((q) => q.board == board),
          ),
          tones.last,
        );
      }
      expect(actions, hasLength(3));
    });

    testWidgets(
      'Large type, reduced motion and solid surfaces at phone width',
      (tester) async {
        tester.view.physicalSize = const Size(320, 1100);
        tester.view.devicePixelRatio = 1;
        final platform = tester.platformDispatcher;
        platform.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        platform.textScaleFactorTestValue = 1.8;
        addTearDown(platform.clearAccessibilityFeaturesTestValue);
        addTearDown(platform.clearTextScaleFactorTestValue);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(SkyLight),
            matching: find.byType(CustomPaint),
          ),
          findsNothing,
        );
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Reduce transparency'));
        await tester.tap(find.text('Reduce transparency'));
        await tester.pumpAndSettle();
        expect(settings.get('reduceTransparency'), true);
        await tester.ensureVisible(find.byTooltip('Close'));
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Dhikr counter'));
        await tester.pumpAndSettle();
        expect(find.text('Tap to count'), findsOneWidget);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        await Scrollable.ensureVisible(
          tester.element(find.text('One ayah')),
          alignment: .4,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('One ayah'));
        await tester.pumpAndSettle();
        expect(find.text('Quest details'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets(
      'Photo selection can be cancelled or removed without completing',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              photoPickerProvider.overrideWithValue(
                _Picker([null, proof, null]),
              ),
            ],
            child: const SidequestApp(),
          ),
        );
        await tester.pumpAndSettle();
        Future<void> tap(Finder finder) async {
          await tester.ensureVisible(finder);
          await tester.tap(finder);
          await tester.pumpAndSettle();
        }

        await tap(find.text('Everyday'));
        await tap(find.text('Start quest'));
        await tap(find.text('Active'));
        await tap(find.text('Tiny landmarks'));
        await tap(find.text('Add photo').last);
        expect(find.text('Complete quest'), findsNothing);
        await tap(find.text('Choose photo'));
        expect(find.text('Complete quest'), findsNothing);
        await tap(find.text('Choose photo'));
        expect(find.text('Complete quest'), findsOneWidget);
        await tap(find.text('Change photo'));
        expect(find.text('Complete quest'), findsOneWidget);
        await tap(find.byTooltip('Remove photo'));
        expect(find.text('Complete quest'), findsNothing);
        await tap(find.byTooltip('Close'));
        expect(find.text('Add photo'), findsOneWidget);
        expect(stats.get(QuestNotifier.key)['totalXp'], 0);
        expect(Hive.lazyBox<Uint8List>(photoBoxName).isEmpty, isTrue);
        await tester.pumpWidget(const SizedBox());
      },
    );

    for (final width in [320, 768, 1280]) {
      testWidgets('Board, completion and progress at $width', (tester) async {
        tester.view.physicalSize = Size(width.toDouble(), 840);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              photoPickerProvider.overrideWithValue(_Picker([proof])),
            ],
            child: const SidequestApp(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('One ayah'), findsOneWidget);
        await tester.tap(find.text("One ayah"));
        await tester.pumpAndSettle();
        expect(find.text('Quest details'), findsOneWidget);
        await tester.tap(find.text('Start quest').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Active'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add photo'));
        await tester.pumpAndSettle();
        expect(find.text('Complete quest'), findsNothing);
        expect(stats.get(QuestNotifier.key)['totalXp'], 0);
        await tester.tap(find.text('Choose photo'));
        await tester.pumpAndSettle();
        expect(find.text('Complete quest'), findsOneWidget);
        expect(stats.get(QuestNotifier.key)['totalXp'], 0);
        await tester.tap(find.text('Complete quest'));
        await tester.pump();
        // Interleave real Hive file I/O with Flutter's fake clock.
        for (
          int i = 0;
          i < 24 && find.byType(Celebration).evaluate().isEmpty;
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 25)),
          );
          await tester.pump(const Duration(milliseconds: 12));
        }
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.byType(Celebration), findsOneWidget);
        await tester.pumpAndSettle();
        expect(find.byType(Celebration), findsNothing);
        expect(find.text('Photo journal'), findsOneWidget);
        await tester.tap(find.byTooltip('Photo grid'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('One ayah'));
        await tester.pumpAndSettle();
        expect(find.text('1 of 1'), findsOneWidget);
        await tester.tap(find.byTooltip('Close photo'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Progress').first);
        await tester.pumpAndSettle();
        expect(find.text('90 XP to Wanderer'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        // Drain any lazy thumbnail reads before leaving the fake async zone.
        bool closed = false;
        Hive.close().then((_) => closed = true);
        for (int i = 0; i < 100 && !closed; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump();
        }
        expect(closed, isTrue);
      });
    }
  });
}
