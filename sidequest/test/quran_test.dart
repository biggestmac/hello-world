import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sidequest/src/features/quran/quran_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'All 114 surahs have Arabic and English for each of 6236 ayahs',
    () async {
      final repo = QuranRepository();
      final chapters = await repo.chapters;
      expect(chapters, hasLength(114));
      expect(await repo.notice, contains('Tanzil Project'));
      var total = 0;
      for (final (i, s) in chapters.indexed) {
        expect(s.id, i + 1);
        final verses = await repo.bundled(s);
        expect(verses, hasLength(s.count));
        total += verses.length;
      }
      expect(total, 6236);
      expect(chapters.first.match('Fatiha'), 1);
      expect(chapters.first.match('الفاتحة'), 1);
      expect(chapters.first.match('opening'), 1);
      expect(chapters.first.match('2:255'), isNull);
      expect(chapters[1].match('2:255'), 255);
      expect(chapters[1].match('2:287'), isNull);
      expect(chapters.last.match('114:6'), 6);
      expect(chapters.last.match('114:0'), isNull);
    },
  );
  test(
    'Openings are separate, lossless and occur only at the start of 113 surahs',
    () async {
      final repo = QuranRepository();
      var headings = 0;
      for (final s in await repo.chapters) {
        for (final v in await repo.bundled(s)) {
          final parts = verseLayout(s.id, v);
          final expected = v.id == 1 && s.id != 9;
          expect(parts.opening.isNotEmpty, expected);
          if (expected) {
            headings++;
            expect(parts.opening.split(' '), hasLength(4));
            expect(parts.opening, endsWith('ٱلرَّحِيمِ'));
            expect(parts.body.isEmpty, s.id == 1);
          }
          expect(
            [parts.opening, parts.body].where((t) => t.isNotEmpty).join(' '),
            v.arabic,
          );
        }
      }
      expect(headings, 113);
    },
  );

  test(
    'Text renders before network validation and concurrent checks coalesce',
    () async {
      final gate = Completer<void>();
      var requests = 0;
      final repo = QuranRepository(
        client: MockClient((request) async {
          requests++;
          await gate.future;
          final en = request.url.path.startsWith('/translations/');
          final edition = en ? 'translations_en-pickthall' : 'text_uthmani';
          final data = jsonDecode(
            await rootBundle.loadString('assets/quran/${edition}_quran.json'),
          )[0];
          return http.Response.bytes(utf8.encode(jsonEncode(data)), 200);
        }),
      );
      final surah = (await repo.chapters).first;
      final first = Completer<void>();
      final results = <Reading>[];
      final readers = [
        for (var i = 0; i < 2; i++)
          repo.watch(surah).forEach((result) {
            results.add(result);
            if (results.length == 2) first.complete();
          }),
      ];
      await first.future;
      expect(results.every((r) => !r.online && r.verses.length == 7), isTrue);
      await Future<void>.delayed(Duration.zero);
      gate.complete();
      await Future.wait(readers);
      expect(requests, 2);
      expect(results.where((r) => r.online), hasLength(2));
    },
  );

  for (final mode in [
    'matching',
    'unavailable',
    'wrong chapter',
    'missing verse',
    'mismatched translation',
  ]) {
    test('Quran JSON with $mode response', () async {
      final requests = <Uri>[];
      final repo = QuranRepository(
        client: MockClient((request) async {
          requests.add(request.url);
          if (mode == 'unavailable') return http.Response('', 503);
          final en = request.url.path.startsWith('/translations/');
          final edition = en ? 'translations_en-pickthall' : 'text_uthmani';
          final data = jsonDecode(
            await rootBundle.loadString('assets/quran/${edition}_quran.json'),
          )[0];
          if (mode == 'wrong chapter') data['id'] = 2;
          if (mode == 'missing verse') data['verses'].removeLast();
          if (mode == 'mismatched translation' && en) {
            data['verses'][0]['translation'] = 'invalid';
          }
          return http.Response.bytes(utf8.encode(jsonEncode(data)), 200);
        }),
      );
      final first = (await repo.chapters).first;
      final result = await repo.read(first);
      expect(
        requests.map((uri) => uri.path),
        unorderedEquals([
          '/text/uthmani/chapters/1.json',
          '/translations/en-pickthall/chapters/1.json',
        ]),
      );
      expect(result.online, mode == 'matching');
      expect(result.verses, await repo.bundled(first));
    });
  }
}
