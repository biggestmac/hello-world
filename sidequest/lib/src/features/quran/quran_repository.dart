import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

class Surah {
  final int id, count;
  final String name, arabic, meaning;
  Surah(Map<String, dynamic> data)
    : id = data['id'],
      count = data['total_verses'],
      name = data['transliteration'],
      arabic = data['name'],
      meaning = data['translation'];

  static String normalized(String text) => text
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9ء-ي]'), '')
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAllMapped(RegExp(r'([aeiou])\1+'), (m) => m[1]!)
      .replaceAll('ah', 'a');

  int? match(String query) {
    final raw = query.trim();
    if (raw.isEmpty) return 1;
    final number = RegExp(r'^(\d+)(?:\s*:\s*(\d*))?$').firstMatch(raw);
    if (number != null) {
      if (int.tryParse(number[1]!) != id) return null;
      final ayah = number[2];
      final i = ayah == null || ayah.isEmpty ? 1 : int.tryParse(ayah);
      return i != null && i >= 1 && i <= count ? i : null;
    }
    final needle = normalized(raw);
    return needle.isNotEmpty &&
            [name, arabic, meaning].any((s) => normalized(s).contains(needle))
        ? 1
        : null;
  }
}

typedef Verse = ({int id, String arabic, String english});
// The Uthmani source includes the opening formula in the first verse.
// Return two verbatim spans solely for layout. In 95 and 97 the first
// word carries an additional shadda, which must remain in the heading.
({String opening, String body}) verseLayout(int chapter, Verse verse) {
  final text = verse.arabic;
  if (verse.id != 1 || chapter == 9) return (opening: '', body: text);
  if (chapter == 1) return (opening: text, body: '');
  final boundary = RegExp(r'^\S+ \S+ \S+ \S+ ').firstMatch(text);
  if (boundary == null) return (opening: '', body: text);
  return (
    opening: text.substring(0, boundary.end - 1),
    body: text.substring(boundary.end),
  );
}

typedef Reading = ({List<Verse> verses, bool online});

class QuranRepository {
  QuranRepository({this.client});
  static final shared = QuranRepository();
  final http.Client? client;
  final _cached = <int, List<Verse>>{};
  final _checking = <int, Future<Reading>>{};

  // Render trusted text before a network round-trip. Concurrent readers
  // share one validation request. Cached text survives a failed check.
  Stream<Reading> watch(Surah surah) async* {
    final id = surah.id;
    final rows = _cached[id] ??= await bundled(surah);
    yield (verses: rows, online: false);
    final fresh = await (_checking[id] ??= read(surah).whenComplete(() {
      _checking.remove(id);
    }));
    if (fresh.online) {
      _cached[id] = fresh.verses;
      yield fresh;
    }
  }

  static const host = 'quran-json.risanb.com';
  Future<List<dynamic>> _asset(String file) async =>
      jsonDecode(await rootBundle.loadString('assets/quran/$file.json'))
          as List;

  late final Future<List<Surah>> chapters = _asset(
    'chapters',
  ).then((rows) => rows.map((r) => Surah(r)).toList(growable: false));
  Future<List<dynamic>>? _ar, _en;
  Future<List<dynamic>> get _arabic =>
      _ar ??= _asset('text_uthmani_quran').catchError((Object e) {
        _ar = null;
        throw e;
      });
  Future<List<dynamic>> get _english =>
      _en ??= _asset('translations_en-pickthall_quran').catchError((Object e) {
        _en = null;
        throw e;
      });
  Future<String> get notice async => (await _arabic).first['notice'];

  List<Verse> _decode(Surah surah, Map ar, Map en) {
    if (ar['id'] != surah.id ||
        en['id'] != surah.id ||
        ar['verses'].length != surah.count ||
        en['verses'].length != surah.count) {
      throw const FormatException('Incomplete surah');
    }
    return List.generate(surah.count, (i) {
      final a = ar['verses'][i], b = en['verses'][i];
      final String text = a['text'], translation = b['translation'];
      if (a['id'] != i + 1 ||
          b['id'] != i + 1 ||
          text.isEmpty ||
          translation.isEmpty) {
        throw const FormatException('Invalid ayah');
      }
      return (id: i + 1, arabic: text, english: translation);
    }, growable: false);
  }

  Future<List<Verse>> bundled(Surah surah) async {
    final parts = await Future.wait([_arabic, _english]);
    return _decode(surah, parts[0][surah.id - 1], parts[1][surah.id - 1]);
  }

  Future<Map> _fetch(String edition, int id) async {
    final url = Uri.https(host, '/$edition/chapters/$id.json');
    final response = await (client?.get(url) ?? http.get(url)).timeout(
      const Duration(seconds: 3),
    );
    if (response.statusCode != 200) {
      throw const FormatException('Chapter unavailable');
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map;
  }

  // Never mix editions or show a partial network response. Only use the
  // requested chapter when every ayah agrees with the packaged edition.
  Future<Reading> read(Surah surah) async {
    final local = bundled(surah);
    final remote =
        Future.wait([
              _fetch('text/uthmani', surah.id),
              _fetch('translations/en-pickthall', surah.id),
            ])
            .then<List<Verse>?>((parts) => _decode(surah, parts[0], parts[1]))
            .timeout(const Duration(milliseconds: 1600), onTimeout: () => null)
            .catchError((Object _) => null);
    final reference = await local;
    final rows = await remote;
    if (rows != null &&
        rows.indexed.every((entry) => entry.$2 == reference[entry.$1])) {
      return (verses: rows, online: true);
    }
    return (verses: reference, online: false);
  }
}
