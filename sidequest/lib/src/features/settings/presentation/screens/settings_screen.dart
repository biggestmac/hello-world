import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../core/services/notification_service.dart';
import '../../../quests/logic/quest_provider.dart';
import '../../../quests/presentation/screens/quest_sheets.dart';
import '../../logic/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool busy = false;
  int seconds = 0;
  Timer? countdown;
  @override
  void dispose() {
    countdown?.cancel();
    super.dispose();
  }

  // Never destroy data while the recovery action is off screen.
  void stageReset() {
    setState(() => seconds = 10);
    countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted ||
          ModalRoute.of(context)?.isCurrent != true ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        timer.cancel();
        if (mounted) setState(() => seconds = 0);
        return;
      }
      if (busy) return;
      setState(() => seconds--);
      if (seconds != 0) return;
      timer.cancel();
      update(() async {
        final nav = Navigator.of(context);
        await ref.read(questProvider.notifier).wipeAllData();
        if (mounted && ModalRoute.of(context)?.isCurrent == true) nav.pop(true);
      });
    });
  }

  String? message;
  double? adjusting;
  Future<void> update(Future<void> Function() run) async {
    setState(() {
      busy = true;
      message = null;
    });
    try {
      await run();
    } catch (_) {
      message = 'Could not save that change. Try again.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(settingsProvider);
    final intensity = adjusting ?? state.glassIntensity.toDouble();
    final contrast = MediaQuery.highContrastOf(context);
    final solid = contrast || state.reduceTransparency;
    final settings = ref.read(settingsProvider.notifier);
    final mode = ref.watch(themeProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetTitle('Settings'),
        gap(16),
        Text('Appearance', style: type(16, weight: 600)),
        gap(8),
        CupertinoSlidingSegmentedControl<ThemeMode>(
          groupValue: mode,
          children: {
            for (final theme in ThemeMode.values)
              theme: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  ['System', 'Light', 'Dark'][theme.index],
                  style: type(14, color: context.ink),
                ),
              ),
          },
          onValueChanged: (t) {
            if (t != null) ref.read(themeProvider.notifier).setTheme(t);
          },
        ),
        gap(24),
        Row(
          children: [
            Expanded(
              child: Text('Glass intensity', style: type(16, weight: 600)),
            ),
            Text(
              solid ? 'Off' : '${intensity.round()}%',
              style: type(16, color: solid ? context.muted : context.blue),
            ),
          ],
        ),
        Slider(
          value: intensity,
          max: 100,
          divisions: 20,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
          semanticFormatterCallback: (v) =>
              'Glass intensity ${v.round()} percent',
          onChanged: solid || busy
              ? null
              : (v) => setState(() => adjusting = v),
          onChangeEnd: (v) async {
            await update(() => settings.setGlassIntensity(v.round()));
            if (mounted) setState(() => adjusting = null);
          },
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Reduce transparency'),
          subtitle: Text(
            contrast
                ? 'High contrast uses solid backgrounds.'
                : 'Use solid backgrounds for cards and controls.',
          ),
          value: state.reduceTransparency,
          onChanged: busy
              ? null
              : (v) => update(() => settings.toggleTransparency(v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Rest mode'),
          subtitle: const Text(
            'Keep your streak while you take time off. Everyday and Islamic quests still last 24 hours.',
          ),
          value: state.vacationMode,
          onChanged: busy
              ? null
              : (v) => update(() async {
                  final quests = ref.read(questProvider.notifier);
                  quests.refresh();
                  if (!v) quests.protectStreak();
                  await settings.toggleVacationMode(v);
                }),
        ),
        if (NotificationService.supported)
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Quest reminders'),
            subtitle: const Text('Daily around 9 am and 9 pm, local time.'),
            value: state.notificationsEnabled,
            onChanged: busy
                ? null
                : (v) => update(() async {
                    final granted = await settings.toggleNotifications(v);
                    if (v && !granted) {
                      message =
                          'Allow notifications in your device settings first.';
                    }
                  }),
          ),
        if (message != null)
          Text(message!, style: type(14, color: context.colors.error)),
        gap(16),
        Text(
          'Your journal, quest photos, dhikr counts and bookmarks stay on this device. Opening a surah requests its chapter number from Quran JSON. Invitations share only quest details.',
          style: type(14, color: context.muted),
        ),
        gap(12),
        TextButton(
          onPressed: () => showLicensePage(
            context: context,
            applicationName: 'Sidequest',
            applicationVersion: '1.11.0',
            applicationLegalese:
                'Quest actions adapted from Skiper UI by @gurvinder-singh02.\nskiper-ui.com/v1/skiper3',
          ),
          child: const Text('Credits and licenses'),
        ),
        if (seconds > 0)
          UndoNotice('Resetting all progress in ${seconds}s', () {
            countdown?.cancel();
            setState(() => seconds = 0);
          })
        else
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: context.colors.error,
              minimumSize: const Size(44, 44),
            ),
            onPressed: busy ? null : stageReset,
            child: const Text('Reset progress'),
          ),
        Text(
          'Reset clears quests, photos, XP, streaks, reading history, bookmarks and dhikr counts. Closing Settings during the countdown cancels it.',
          style: type(13, color: context.muted),
        ),
      ],
    );
  }
}
