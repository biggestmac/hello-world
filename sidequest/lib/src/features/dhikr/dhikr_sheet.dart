import 'package:sidequest/src/shared/widgets/mode_palette.dart';
import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../shared/widgets/glass_card.dart';
import '../quests/presentation/screens/quest_sheets.dart';

/// Counts remain separate from quests, invitations, streaks and XP.
/// They are kept in the stats box so the app's reset also clears them.
class DhikrSheet extends StatefulWidget {
  const DhikrSheet({super.key});

  @override
  State<DhikrSheet> createState() => _DhikrSheetState();
}

class _DhikrSheetState extends State<DhikrSheet> {
  static const phrases = {
    'SubhanAllah': 'Glory be to Allah',
    'Alhamdulillah': 'All praise is due to Allah',
    'Allahu Akbar': 'Allah is the Greatest',
  };
  static const storageKey = 'dhikr.v1';
  final box = Hive.box('stats');
  late final Map saved = box.get(storageKey, defaultValue: const {});
  late String phrase = phrases.containsKey(saved['phrase'])
      ? saved['phrase'] as String
      : phrases.keys.first;
  late final counts = {
    for (final name in phrases.keys) name: (saved[name] as int?) ?? 0,
  };
  int get count => counts[phrase]!;
  int revision = 0;
  bool failed = false;

  Future<void> save() async {
    final version = ++revision;
    setState(() => failed = false);
    try {
      await box.put(storageKey, {'phrase': phrase, ...counts});
    } catch (_) {
      if (mounted && version == revision) setState(() => failed = true);
    }
  }

  void adjust(int delta) {
    HapticFeedback.selectionClick();
    previous = null;
    counts[phrase] = count + delta;
    save();
  }

  Timer? expiry;
  int? previous;

  void reset() {
    previous = count;
    counts[phrase] = 0;
    save();
    expiry?.cancel();
    expiry = Timer(const Duration(seconds: 6), () {
      if (mounted) setState(() => previous = null);
    });
  }

  @override
  void dispose() {
    expiry?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetTitle('Dhikr counter'),
        gap(8),
        Center(child: art('beads', 80, ModePalette.north)),
        gap(8),
        Center(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: phrase,
              isExpanded:
                  MediaQuery.sizeOf(context).width / context.scale < 280,
              borderRadius: BorderRadius.circular(20),
              icon: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(
                  CupertinoIcons.chevron_down,
                  color: context.blue,
                  size: 18,
                ),
              ),
              style: type(
                22,
                weight: 600,
                color: context.ink,
              ).copyWith(fontFamily: 'Manrope'),
              items: [
                for (final name in phrases.keys)
                  DropdownMenuItem(
                    value: name,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Center(
                        widthFactor: 1,
                        child: Text(name, textAlign: TextAlign.center),
                      ),
                    ),
                  ),
              ],
              itemHeight: null,
              onChanged: (name) {
                if (name == null || name == phrase) return;
                previous = null;
                phrase = name;
                save();
              },
            ),
          ),
        ),
        Text(
          phrases[phrase]!,
          style: type(16, color: context.muted),
          textAlign: TextAlign.center,
        ),
        gap(24),
        Center(
          child: Semantics(
            label: 'Count $phrase',
            value: '$count',
            button: true,
            liveRegion: true,
            onTap: () => adjust(1),
            excludeSemantics: true,
            child: SizedBox.square(
              dimension: 196,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  shape: const CircleBorder(),
                  backgroundColor: const Color(0xff086450),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(24),
                ),
                onPressed: () => adjust(1),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$count', style: type(64, weight: 500, height: 1.1)),
                      gap(8),
                      Text('Tap to count', style: type(15, weight: 600)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        gap(16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          children: [
            TextButton.icon(
              icon: const Icon(CupertinoIcons.arrow_uturn_left, size: 18),
              label: const Text('Undo'),
              onPressed: count == 0 ? null : () => adjust(-1),
            ),
            TextButton.icon(
              icon: const Icon(CupertinoIcons.arrow_counterclockwise, size: 18),
              label: const Text('Reset'),
              onPressed: count == 0 ? null : reset,
            ),
          ],
        ),
        gap(12),
        if (previous != null)
          UndoNotice('Count reset', () {
            counts[phrase] = previous!;
            previous = null;
            save();
          }, label: 'Undo reset'),
        if (failed)
          ActionPill('Count not saved. Retry', save, danger: true)
        else
          Text(
            'Each phrase has its own count on this device.',
            textAlign: TextAlign.center,
            style: type(14, color: context.muted),
          ),
      ],
    );
  }
}
