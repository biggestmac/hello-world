import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/services/notification_service.dart';

final settingsBoxProvider = Provider<Box>((ref) {
  return Hive.box('settings');
});

// --- Theme ---

class ThemeNotifier extends StateNotifier<ThemeMode> {
  final Box box;

  ThemeNotifier(this.box) : super(_loadTheme(box));

  static ThemeMode _loadTheme(Box box) {
    final saved = box.get('themeMode', defaultValue: 'system');
    switch (saved) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  void setTheme(ThemeMode mode) {
    state = mode;
    String value;
    switch (mode) {
      case ThemeMode.light:
        value = 'light';
        break;
      case ThemeMode.dark:
        value = 'dark';
        break;
      default:
        value = 'system';
    }
    box.put('themeMode', value);
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  final box = ref.watch(settingsBoxProvider);
  return ThemeNotifier(box);
});

// --- General Settings (Notifications, Vacation Mode) ---

class SettingsState {
  final bool notificationsEnabled;
  final bool vacationMode;
  final bool reduceTransparency;
  final int glassIntensity;

  double get glass => reduceTransparency ? 0 : glassIntensity / 100;

  SettingsState({
    required this.notificationsEnabled,
    required this.vacationMode,
    this.reduceTransparency = false,
    this.glassIntensity = 90,
  });

  SettingsState copyWith({
    bool? notificationsEnabled,
    bool? vacationMode,
    bool? reduceTransparency,
    int? glassIntensity,
  }) {
    return SettingsState(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      vacationMode: vacationMode ?? this.vacationMode,
      reduceTransparency: reduceTransparency ?? this.reduceTransparency,
      glassIntensity: glassIntensity ?? this.glassIntensity,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final Box box;

  SettingsNotifier(this.box)
    : super(
        SettingsState(
          notificationsEnabled: box.get(
            'notificationsEnabled',
            defaultValue: false,
          ),
          reduceTransparency: box.get(
            'reduceTransparency',
            defaultValue: false,
          ),
          glassIntensity: (box.get('glassIntensity', defaultValue: 90) as int)
              .clamp(0, 100),
          vacationMode: box.get('vacationMode', defaultValue: false),
        ),
      );

  Future<bool> toggleNotifications(bool enabled) async {
    final result = await NotificationService().configure(enabled);
    await box.put('notificationsEnabled', result);
    state = state.copyWith(notificationsEnabled: result);
    return result;
  }

  Future<void> setGlassIntensity(int percent) async {
    final value = percent.clamp(0, 100);
    await box.put('glassIntensity', value);
    state = state.copyWith(glassIntensity: value);
  }

  Future<void> toggleTransparency(bool reduce) async {
    await box.put('reduceTransparency', reduce);
    state = state.copyWith(reduceTransparency: reduce);
  }

  Future<void> toggleVacationMode(bool enabled) async {
    await box.put('vacationMode', enabled);
    state = state.copyWith(vacationMode: enabled);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) {
    final box = ref.watch(settingsBoxProvider);
    return SettingsNotifier(box);
  },
);
