import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sidequest/main.dart';
import 'package:sidequest/src/features/quests/data/quest_model.dart';
import 'package:sidequest/src/features/quests/data/quest_photo.dart';
import 'package:sidequest/src/features/quests/logic/quest_provider.dart';
import 'package:sidequest/src/features/quests/presentation/screens/quest_card.dart';
import 'package:sidequest/src/features/stats/presentation/screens/photo_journal.dart';
import 'package:sidequest/src/shared/widgets/nav_scaffold.dart';

/// Finishing a quest adds a page: the photo keeps its own proportions and the
/// title and date sit directly under it.
void main() {
  late Directory dir;
  late QuestPhoto landscape;
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final family in ['DMSans', 'Manrope']) {
      final loader = FontLoader(family)
        ..addFont(rootBundle.load('assets/$family.ttf'));
      await loader.load();
    }
    Hive.registerAdapter(QuestModelAdapter());
    // A 3:2 image stands in for a landscape photo.
    landscape = await QuestPhoto.fromFile(XFile('assets/ui/outings.webp'));
  });
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('sq-journal');
    Hive.init(dir.path);
    await Hive.openLazyBox<Uint8List>(photoBoxName);
    await Hive.openBox<QuestModel>('quests');
    await Hive.openBox('stats', bytes: Uint8List(0));
    await Hive.openBox('settings', bytes: Uint8List(0));
    JournalImage.aspects.clear();
  });
  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Future<ProviderContainer> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(NavScaffold)));
  }

  testWidgets('The empty journal leads back to the quests', (tester) async {
    final container = await launch(tester);
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Photo journal'));
    await tester.pumpAndSettle();
    expect(find.text('Your journal is ready'), findsOneWidget);
    expect(find.byTooltip('Photo grid'), findsNothing);
    await tester.tap(find.text('Find a quest'));
    await tester.pumpAndSettle();
    expect(container.read(sectionProvider), 0);
    expect(find.byType(QuestCard), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('A new page keeps the photo shape with title and date', (
    tester,
  ) async {
    final container = await launch(tester);
    final quests = container.read(questProvider.notifier);
    final pick = container.read(questProvider).availableQuests.first;
    expect(quests.start(pick), isTrue);
    final active = container.read(questProvider).activeQuests.single;
    // Complete in the test zone, as the app does, and let storage finish.
    var done = false;
    quests.completeQuest(active, photo: landscape).then((_) => done = true);
    for (int i = 0; i < 100 && !done; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(done, isTrue);
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => const PhotoJournal(celebrate: true),
      ),
    );
    // The completion burst runs for a moment; step time forward instead of
    // waiting for every ticker to settle.
    for (int i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // Let the photo decode so the print can take its proportions.
    for (int i = 0; i < 20 && JournalImage.aspects.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(seconds: 1));
    expect(JournalImage.aspects[active.id], closeTo(1.5, .02));
    final photo = tester.getSize(
      find.byWidgetPredicate((w) => w is JournalImage && w.natural),
    );
    expect(photo.width / photo.height, closeTo(1.5, .03));
    final date = DateFormat(
      'EEEE, MMMM d',
    ).format(container.read(questProvider).finishes[active.id]!);
    expect(find.text(date), findsOneWidget);
    expect(find.text('New page'), findsOneWidget);
    final title = find.text(active.title);
    expect(title, findsOneWidget);
    // Title and date sit just under the photo, on screen at phone size.
    final photoBottom = tester
        .getBottomLeft(
          find.byWidgetPredicate((w) => w is JournalImage && w.natural),
        )
        .dy;
    expect(tester.getTopLeft(title).dy - photoBottom, lessThan(60));
    expect(tester.getBottomLeft(title).dy, lessThan(844));
    await tester.pumpWidget(const SizedBox());
    // Drain lazy photo reads before leaving the fake async zone.
    var closed = false;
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
