import 'dart:convert';
import 'dart:math';
import 'package:uuid/uuid.dart';
import 'package:characters/characters.dart' show Characters;
import 'quest_model.dart';

import 'legacy_catalog.dart';

// SQ2 positions are permanent. Each column is one daily slot. Even positions
// are solo activities, odd positions are activities to share.
const catalog = [
  (
    'One ayah',
    'Read a verse of the Qur’an and its meaning. What stays with you?',
    'quran',
    1,
    'Qur’an',
  ),
  (
    'Share some dates',
    'Offer a friend a date or a snack. Say Bismillah and take a break together.',
    'dates',
    1,
    'Kindness',
  ),
  (
    'A moment of dhikr',
    'Pause and say SubhanAllah slowly. Think about what the words mean.',
    'beads',
    2,
    'Dhikr',
  ),
  (
    'Walk to the masjid',
    'Invite a friend to walk to the mosque for a prayer you can attend together.',
    'rug',
    2,
    'Prayer',
  ),
  (
    'Quiet sadaqah',
    'Do a kindness in private. Try clearing a shared space before anyone asks.',
    'lantern',
    3,
    'Giving',
  ),
  (
    'Tea with family',
    'Make time for tea with a relative. Ask about an Eid they remember.',
    'tea',
    3,
    'Family',
  ),

  (
    'Three blessings',
    'Name three small things you’re grateful for today. Say Alhamdulillah for each.',
    'sun',
    1,
    'Gratitude',
  ),
  (
    'Start with salam',
    'Greet someone new with “Assalamu alaykum” and ask how their day is going.',
    'speech_balloon',
    1,
    'Community',
  ),
  (
    'A du’a for a friend',
    'Think of someone going through a hard time. Ask Allah to make it easier for them.',
    'lotus',
    2,
    'Du’a',
  ),
  (
    'A note of thanks',
    'Write a short thank-you to someone who taught you something about Islam.',
    'love_letter',
    2,
    'Gratitude',
  ),
  (
    'Care for a plant',
    'Water a thirsty plant. Notice one detail in Allah’s creation you usually miss.',
    'herb',
    3,
    'Creation',
  ),
  (
    'A place at lunch',
    'Invite someone sitting alone to join your group. Make room for them in the conversation.',
    'sandwich',
    3,
    'Community',
  ),

  (
    'Notice a small life',
    'Watch a bird or an insect for a minute. Reflect on how Allah provides for it.',
    'butterfly',
    1,
    'Creation',
  ),
  (
    'Learn together',
    'Ask a friend which surah they return to. Read its meaning together.',
    'books',
    1,
    'Qur’an',
  ),
  (
    'Before you pray',
    'Set your phone aside and find a quiet space to prepare for your next salah.',
    'rug',
    2,
    'Prayer',
  ),
  (
    'A family story',
    'Ask someone at home to tell you about a time a neighbor helped them.',
    'open_book',
    2,
    'Family',
  ),
  (
    'Clear the way',
    'On your usual walk, move a small, safe obstacle out of the path for others.',
    'world_map',
    3,
    'Kindness',
  ),
  (
    'Make teams fair',
    'Invite someone who often gets left out to play. Help everyone get a turn.',
    'soccer_ball',
    3,
    'Fairness',
  ),

  (
    'A fresh intention',
    'Choose one ordinary task. Before you begin, think about doing it for Allah’s sake.',
    'pencil',
    1,
    'Intention',
  ),
  (
    'Call a relative',
    'Give a relative a call. Ask what’s new and give them time to tell you.',
    'tea',
    1,
    'Family',
  ),
  (
    'At sunset',
    'Watch the sky change color. Make du’a for someone who came to mind today.',
    'sunset',
    2,
    'Du’a',
  ),
  (
    'Teach a phrase',
    'With a friend, pick a phrase of dhikr and learn its meaning together.',
    'beads',
    2,
    'Dhikr',
  ),
  (
    'Lend a hand',
    'Help prepare a meal at home. Take care of the washing up as well.',
    'cooking',
    3,
    'Service',
  ),
  (
    'A neighbor’s share',
    'Pack an extra portion of food with your family. Offer it to a neighbor.',
    'dates',
    3,
    'Giving',
  ),
  (
    'After the adhan',
    'Set aside one quiet minute after the call to prayer to make du’a.',
    'masjid',
    1,
    'Prayer',
  ),
  (
    'A letter of thanks',
    'Ask a friend to help write a thank-you note to someone who looks after your masjid.',
    'envelope',
    1,
    'Community',
  ),
  (
    'Give a seed a start',
    'Plant a seed in a spare pot. Find a place where you’ll remember to water it.',
    'olive',
    2,
    'Creation',
  ),
  (
    'Food shelf partners',
    'Look up what your local food bank needs. Put a bag together with a friend or relative.',
    'groceries',
    2,
    'Giving',
  ),
  (
    'Water for a guest',
    'Fill a clean jug and set out cups for the next people to arrive at a gathering.',
    'flask',
    3,
    'Service',
  ),
  (
    'A sweet welcome',
    'Bring a small treat to share after a gathering. Invite someone new to sit with you.',
    'baklava',
    3,
    'Community',
  ),
  (
    'A familiar surah',
    'Read the meaning of a short surah you know by heart. Which line do you want to remember?',
    'quran',
    1,
    'Qur’an',
  ),
  (
    'Say their name',
    'Ask a friend what they hope for this week. Remember them by name in your next du’a.',
    'envelope',
    1,
    'Du’a',
  ),
  (
    'A little less water',
    'Notice how much water you use for wudu. Turn the tap off between steps.',
    'flask',
    2,
    'Care',
  ),
  (
    'Room for another',
    'With a friend, straighten the shared prayer space and make a clear path to the door.',
    'masjid',
    2,
    'Service',
  ),
  (
    'A gift in secret',
    'Choose a book in good condition and leave it at a community book exchange.',
    'books',
    3,
    'Giving',
  ),
  (
    'Pass the recipe on',
    'Make a family dish with someone older. Write down the step they know by feel.',
    'baklava',
    3,
    'Family',
  ),
];

// Preserve old SQ1 numbers. Append new Everyday quests in groups of six.
const everyday = [
  ...legacyCatalog,
  (
    'Tiny landmarks',
    'Take three close-ups on your walk. See if you can tell where each one was taken by tonight.',
    'instant',
    1,
  ),
  (
    'Sundae swap',
    'You choose the base, a friend picks the toppings. Name your new dessert after an inside joke.',
    'sundae',
    1,
  ),
  (
    'Tourist for an hour',
    'Pack some water and visit a free spot in town you’ve always walked past.',
    'backpack',
    2,
  ),
  (
    'Wheel buddies',
    'Take a friend to a rink. Pick one move you can both practice, then try it in sync.',
    'skates',
    2,
  ),
  (
    'Wear a memory',
    'Pick colors from a favorite day and braid them into a bracelet using spare thread.',
    'bands',
    3,
  ),
  (
    'Treasure trail',
    'Hide a small prize at home. Write three clues and challenge a friend to find it.',
    'chest',
    3,
  ),
  (
    'A postcard view',
    'Find a view of your town that belongs on a postcard. Take a picture and give it a caption.',
    'instant',
    1,
  ),
  (
    'Switch captains',
    'Each friend gets five minutes to lead a walk. Pick a new captain at every stop.',
    'backpack',
    1,
  ),
  (
    'One scoop review',
    'Try an unusual snack combination from home. Write a food review in exactly six words.',
    'sundae',
    2,
  ),
  (
    'Five-minute teachers',
    'Teach a friend one tiny skill. Swap roles and see what you can learn in five minutes.',
    'bands',
    2,
  ),
  (
    'Draw a treasure map',
    'Map your neighborhood from memory. Mark the spot with the best view as the treasure.',
    'chest',
    3,
  ),
  (
    'Photo bingo',
    'Make a grid of nine things to spot together. Photograph a whole row on a walk.',
    'instant',
    3,
  ),
  (
    'Throwback photo',
    'Recreate an old photo using whatever you can find around the house.',
    'instant',
    1,
  ),
  (
    'Color twins',
    'Pick a color without showing each other your clothes. Meet up wearing as much of it as you can.',
    'bands',
    1,
  ),
  (
    'Bench explorer',
    'Find a bench on a familiar route. Sit there for ten minutes and sketch what goes past.',
    'backpack',
    2,
  ),
  (
    'A secret ingredient',
    'Pick an ingredient together. Each make a different snack using it, then trade a bite.',
    'sundae',
    2,
  ),
  (
    'Make a time capsule',
    'Seal a note, a small drawing and a prediction in an envelope. Pick a date to open it.',
    'chest',
    3,
  ),
  (
    'Park Olympics',
    'Set up three silly events in the park. Try a slow race, a sock toss and a balance contest.',
    'skates',
    3,
  ),
  (
    'Pocket gallery',
    'Choose three photos from your week. Put them in an album with a title that links them.',
    'instant',
    1,
  ),
  (
    'A new face',
    'Ask a friend to introduce you to someone at a club. Find a hobby you both enjoy.',
    'bands',
    1,
  ),
  (
    'A free afternoon',
    'Find one free event at the library or community center. Put it on your calendar.',
    'backpack',
    2,
  ),
  (
    'Mystery portraits',
    'Draw each other without looking at the paper. Sign your work and swap portraits.',
    'instant',
    2,
  ),
  (
    'Practice lap',
    'Pick a safe, flat loop and practice a new footwork pattern on skates or on foot.',
    'skates',
    3,
  ),
  (
    'The clue exchange',
    'Each hide a note at home. Send a close-up photo as the only clue and race to find both.',
    'chest',
    3,
  ),
];

const _dayTopics = [
  'Photography',
  'Food',
  'Outdoors',
  'Play',
  'Creative',
  'Adventure',
  'Photography',
  'Outdoors',
  'Food',
  'Skills',
  'Creative',
  'Photography',
  'Photography',
  'Style',
  'Outdoors',
  'Food',
  'Creative',
  'Play',
  'Photography',
  'Community',
  'Outdoors',
  'Creative',
  'Play',
  'Adventure',
];

const categories = ['Solo', 'Together'];
const rewards = [10, 25, 50];
const ranks = [
  ('Novice', 0),
  ('Wanderer', 100),
  ('Explorer', 300),
  ('Trailblazer', 750),
  ('Legend', 1500),
];

enum Board {
  everyday('SQ1-'),
  islamic('SQ2-'),
  impact('SQ3-');

  const Board(this.prefix);
  final String prefix;
  int get count => switch (this) {
    everyday => everydayCount,
    islamic => catalog.length,
    impact => impactCatalog.length,
  };
}

int get everydayCount => everyday.length;
const services = ['Direct service', 'Indirect service', 'Advocacy', 'Research'];

// SQ3 invitation IDs are append-only. Each pair is one solo and one team action.
const impactCatalog = [
  (
    'Plant rescue',
    'Ask the gardener which plant needs care. Follow their advice and check back in a week.',
    'olive',
    1,
    'Direct service',
  ),
  (
    'Book swap',
    'Ask your librarian which books are missing. Collect requested titles and set up a swap shelf.',
    'books',
    1,
    'Indirect service',
  ),
  (
    'Refill reminder',
    'Find a working water refill point. Ask to put up a sign so others can find it too.',
    'flask',
    2,
    'Advocacy',
  ),
  (
    'Waste detectives',
    'Count unopened food left after lunch for two days. Share one fix with the canteen team.',
    'groceries',
    2,
    'Research',
  ),
  (
    'Reading buddies',
    'With a teacher, help a younger reader practise a page they choose. Ask what helped.',
    'open_book',
    3,
    'Direct service',
  ),
  (
    'Pencil library',
    'Ask your class what supplies run out. Build a borrow box and check it again next week.',
    'pencil',
    3,
    'Indirect service',
  ),
  (
    'Quiet corners',
    'Compare noise in three study areas. Share a map of the quietest spots with your class.',
    'headphone',
    1,
    'Research',
  ),
  (
    'Open the game',
    'Ask what keeps classmates out of games. Try a new rule together so more people can play.',
    'soccer_ball',
    1,
    'Direct service',
  ),
  (
    'Second side',
    'Ask a teacher for safe, blank-backed scrap paper. Turn it into sketch pads for art class.',
    'artist_palette',
    2,
    'Indirect service',
  ),
  (
    'A kinder chat',
    'Ask your class about hurtful chat habits. Design a poster with three kinder alternatives.',
    'speech_balloon',
    2,
    'Advocacy',
  ),
  (
    'Step-free routes',
    'With staff approval, map barriers on a school path. Send your findings to facilities.',
    'world_map',
    3,
    'Research',
  ),
  (
    'Lunch table',
    'Host a welcome table with a teacher. Invite new students to join and ask what would help.',
    'sandwich',
    3,
    'Direct service',
  ),
  (
    'Lights out',
    'Ask staff where lights stay on needlessly. Get permission to add a reminder by the switch.',
    'sun',
    1,
    'Advocacy',
  ),
  (
    'Pack with purpose',
    'Ask a local charity what it needs. With an adult, sort approved donations for delivery.',
    'backpack',
    1,
    'Indirect service',
  ),
  (
    'Tech buddy',
    'Ask a relative what phone task feels tricky. Practise it together without handling passwords.',
    'love_letter',
    2,
    'Direct service',
  ),
  (
    'Pollinator patrol',
    'Count flower visitors in two school gardens. Share the results with the gardening club.',
    'butterfly',
    2,
    'Research',
  ),
  (
    'Welcome map',
    'Ask new students what was hard to find. Make a simple school map for the welcome desk.',
    'envelope',
    3,
    'Indirect service',
  ),
  (
    'Shade for all',
    'Find a hot waiting area at school. Gather feedback and ask staff for a shaded spot.',
    'deciduous_tree',
    3,
    'Advocacy',
  ),
];

extension QuestInfo on QuestModel {
  bool get together => category == 'Together' || category == 'Social';
  String get group => together ? 'Together' : 'Solo';
  int get slot =>
      catalog.indexWhere((item) => item.$1 == title && item.$2 == description);
  int get daySlot =>
      everyday.indexWhere((item) => item.$1 == title && item.$2 == description);
  Board get board => impact
      ? Board.impact
      : islamic
      ? Board.islamic
      : Board.everyday;
  int get impactSlot => impact
      ? impactCatalog.indexWhere(
          (e) => e.$1 == title && e.$2 == description && e.$5 == service,
        )
      : -1;
  String get art {
    if (impact) return impactSlot >= 0 ? impactCatalog[impactSlot].$3 : 'olive';
    final index = slot;
    if (index >= 0) return catalog[index].$3;
    final old = daySlot;
    if (old >= 0) return everyday[old].$3;
    return together ? 'tea' : 'lantern';
  }

  String get topic =>
      service ??
      (slot >= 0
          ? catalog[slot].$5
          : daySlot >= 0
          ? (daySlot < legacyCatalog.length
                ? 'Adventure'
                : _dayTopics[daySlot - legacyCatalog.length])
          : 'Custom');
  bool get islamic => !impact && slot >= 0;
  bool get suggested => impact ? impactSlot >= 0 : islamic || daySlot >= 0;
  String get invite {
    if (impact) {
      final i = impactSlot;
      if (i >= 0 &&
          impactCatalog[i].$4 == tier &&
          categories[i % 2] == category) {
        return 'SQ3-$i';
      }
      return 'SQI-${base64Url.encode(utf8.encode(jsonEncode([title, description, group, tier, service])))}';
    }
    final index = slot;
    if (index >= 0 &&
        catalog[index].$4 == tier &&
        categories[index % 2] == category) {
      return 'SQ2-$index';
    }
    final old = daySlot;
    if (old >= 0 &&
        everyday[old].$4 == tier &&
        categories[old % 2] == category) {
      return 'SQ1-$old';
    }
    return 'SQC-${base64Url.encode(utf8.encode(jsonEncode([title, description, group, tier])))}';
  }
}

QuestModel suggestion(
  int index,
  DateTime now, {
  bool islamic = true,
  bool impact = false,
}) {
  if (impact) {
    final e = impactCatalog[index];
    return QuestModel(
      id: const Uuid().v4(),
      title: e.$1,
      description: e.$2,
      category: categories[index % 2],
      tier: e.$4,
      createdAt: now,
      service: e.$5,
    );
  }
  final item = islamic
      ? (
          catalog[index].$1,
          catalog[index].$2,
          catalog[index].$3,
          catalog[index].$4,
        )
      : everyday[index];
  return QuestModel(
    id: const Uuid().v4(),
    title: item.$1,
    description: item.$2,
    category: categories[index % 2],
    tier: item.$4,
    createdAt: now,
  );
}

List<QuestModel> picks(
  DateTime now,
  Set<String> exclude, {
  bool first = false,
  bool islamic = true,
  bool impact = false,
  Set<String> active = const {},
}) {
  final random = Random();
  final count = impact
      ? impactCatalog.length
      : islamic
      ? catalog.length
      : everyday.length;
  String title(int i) => impact
      ? impactCatalog[i].$1
      : islamic
      ? catalog[i].$1
      : everyday[i].$1;
  final result = <QuestModel>[];
  for (var slot = 0; slot < 6; slot++) {
    final options = [
      for (var i = slot; i < count; i += 6)
        if (!active.contains(title(i))) i,
    ];
    if (options.isEmpty) continue;
    final fresh = options.where((i) => !exclude.contains(title(i))).toList();
    final pool = fresh.isEmpty ? options : fresh;
    final lead = impact || islamic ? slot : slot + legacyCatalog.length;
    final index = first
        ? (pool.contains(lead) ? lead : pool.first)
        : pool[random.nextInt(pool.length)];
    result.add(suggestion(index, now, islamic: islamic, impact: impact));
  }
  return result;
}

bool validSize(String title, String body) =>
    Characters(title).length <= 60 &&
    Characters(body).length <= 200 &&
    utf8.encode(jsonEncode([title, body])).length <= 1350;

QuestModel? parseInvite(String raw, DateTime now) {
  final code = raw.trim().split('#join=').last;
  if (code.length > 2048) return null;
  if (code.startsWith('SQ3-')) {
    final i = int.tryParse(code.substring(4));
    return i != null && i >= 0 && i < impactCatalog.length
        ? suggestion(i, now, impact: true)
        : null;
  }
  if (code.startsWith('SQ2-') || code.startsWith('SQ1-')) {
    final i = int.tryParse(code.substring(4));
    if (i == null || i < 0) return null;
    if (code.startsWith('SQ2-')) {
      return i < catalog.length ? suggestion(i, now) : null;
    }
    return i < everyday.length ? suggestion(i, now, islamic: false) : null;
  }
  if (code.startsWith('SQC-') || code.startsWith('SQI-')) {
    try {
      final value = jsonDecode(
        utf8.decode(base64Url.decode(code.substring(4))),
      );
      String? service;
      if (code.startsWith('SQI-')) {
        if (value is! List ||
            value.length != 5 ||
            !services.contains(value.last)) {
          return null;
        }
        service = value.removeLast() as String;
      }
      if (value case [String title, String body, String group, int tier]) {
        if (title.trim().isNotEmpty &&
            validSize(title, body) &&
            categories.contains(group) &&
            tier >= 1 &&
            tier <= 3) {
          return QuestModel(
            id: const Uuid().v4(),
            title: title.trim(),
            service: service,
            description: body.trim(),
            category: group,
            tier: tier,
            createdAt: now,
          );
        }
      }
    } on FormatException {
      return null;
    }
  }
  return null;
}
