import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sidequest/main.dart';
import 'package:sidequest/src/features/quests/data/quest_model.dart';
import 'package:sidequest/src/features/quests/data/quest_photo.dart';
import 'package:sidequest/src/features/quests/presentation/screens/quest_card.dart';

/// The deck is direct manipulation: while the finger is down the focused card
/// moves with it, and once it lifts the page indicator names the card that
/// actually landed in the center.
void main() {
  late Directory dir;
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final family in ['DMSans', 'Manrope']) {
      final loader = FontLoader(family)
        ..addFont(rootBundle.load('assets/$family.ttf'));
      await loader.load();
    }
    Hive.registerAdapter(QuestModelAdapter());
  });
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('sq-deck');
    Hive.init(dir.path);
    await Hive.openLazyBox<Uint8List>(photoBoxName);
    await Hive.openBox<QuestModel>('quests');
    await Hive.openBox('stats', bytes: Uint8List(0));
    await Hive.openBox('settings', bytes: Uint8List(0));
  });
  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Future<void> launch(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ProviderScope(child: SidequestApp()));
    await tester.pumpAndSettle();
  }

  String focused(WidgetTester tester) => tester
      .widgetList<QuestCard>(find.byType(QuestCard))
      .firstWhere((c) => c.featured)
      .quest
      .title;

  // The card nearest the center of the deck, measured after every transform.
  String centered(WidgetTester tester) {
    final mid = tester.getCenter(find.byType(PageView)).dx;
    final cards = find.byType(QuestCard).evaluate().toList()
      ..sort((a, b) {
        double off(Element e) =>
            ((e.renderObject! as RenderBox).localToGlobal(Offset.zero).dx +
                    (e.renderObject! as RenderBox).size.width / 2 -
                    mid)
                .abs();
        return off(a).compareTo(off(b));
      });
    return (cards.first.widget as QuestCard).quest.title;
  }

  String indicator(WidgetTester tester) {
    final node = tester.getSemantics(
      find.bySemanticsLabel('Quest cards').first,
    );
    return node.getSemanticsData().value;
  }

  double left(WidgetTester tester, String title) {
    final card = find.byWidgetPredicate(
      (w) => w is QuestCard && w.quest.title == title,
    );
    return tester.getTopLeft(card).dx;
  }

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets('Half drag, reverse and release at ${size.width.toInt()}', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await launch(tester, size);
      final first = focused(tester);
      final start = left(tester, first);
      final center = tester.getCenter(find.byType(PageView));
      final gesture = await tester.startGesture(center);
      // Move in small steps like a finger, past the slop.
      for (int i = 0; i < 12; i++) {
        await gesture.moveBy(const Offset(-10, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      final moved = start - left(tester, first);
      // The focused card follows the finger 1:1. Its edge may move in by the
      // few points its gentle scale takes, never by the drag slop.
      expect(moved, greaterThan(112), reason: 'card lags the finger: $moved');
      // The action row does not swap while the finger is down.
      expect(focused(tester), first);
      for (int i = 0; i < 6; i++) {
        await gesture.moveBy(const Offset(-10, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      // Reverse most of the way and pause before lifting.
      for (int i = 0; i < 14; i++) {
        await gesture.moveBy(const Offset(10, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump(const Duration(milliseconds: 120));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(centered(tester), first);
      expect(focused(tester), first);
      expect(indicator(tester), startsWith('1 of'));

      // Past halfway and held still: the next card lands, and the indicator
      // agrees with it.
      final step = tester.getSize(find.byType(PageView)).width;
      final page = step * _fraction(tester);
      final g2 = await tester.startGesture(center);
      final total = page * .62;
      for (double d = 0; d < total; d += 10) {
        await g2.moveBy(const Offset(-10, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump(const Duration(milliseconds: 160));
      await g2.up();
      await tester.pumpAndSettle();
      final landed = centered(tester);
      expect(landed, isNot(first));
      expect(focused(tester), landed);
      expect(indicator(tester), startsWith('2 of'));
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
    });
  }
}

double _fraction(WidgetTester tester) =>
    tester.widget<PageView>(find.byType(PageView)).controller!.viewportFraction;
