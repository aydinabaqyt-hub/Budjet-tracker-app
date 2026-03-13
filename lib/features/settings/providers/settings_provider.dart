import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../data/models/settings_model.dart';

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsModel>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<SettingsModel> {
  @override
  SettingsModel build() {
    return ref.watch(settingsRepositoryProvider).loadSettings();
  }

  Future<void> syncNotifications() async {
    final notificationService = ref.watch(notificationServiceProvider);
    if (state.notificationsEnabled) {
      await notificationService.scheduleDailyReminder(
        hour: state.reminderHour,
        minute: state.reminderMinute,
      );
    } else {
      await notificationService.cancelDailyReminder();
    }
  }

  Future<void> updateCurrency(String value) async {
    state = state.copyWith(currencyCode: value);
    await ref.watch(settingsRepositoryProvider).saveSettings(state);
  }

  Future<void> updateTheme(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await ref.watch(settingsRepositoryProvider).saveSettings(state);
  }

  Future<void> updateNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await ref.watch(settingsRepositoryProvider).saveSettings(state);

    final notificationService = ref.watch(notificationServiceProvider);
    if (enabled) {
      await notificationService.scheduleDailyReminder(
        hour: state.reminderHour,
        minute: state.reminderMinute,
      );
    } else {
      await notificationService.cancelDailyReminder();
    }
  }

  Future<void> updateReminderTime(TimeOfDay time) async {
    state = state.copyWith(
      reminderHour: time.hour,
      reminderMinute: time.minute,
    );
    await ref.watch(settingsRepositoryProvider).saveSettings(state);

    if (state.notificationsEnabled) {
      await ref
          .watch(notificationServiceProvider)
          .scheduleDailyReminder(
            hour: state.reminderHour,
            minute: state.reminderMinute,
          );
    }
  }

  Future<void> completeOnboarding() {
    return ref.watch(settingsRepositoryProvider).setOnboardingComplete(true);
  }

  Future<void> resetOnboarding() {
    return ref.watch(settingsRepositoryProvider).setOnboardingComplete(false);
  }

  bool isOnboardingComplete() {
    return ref.watch(settingsRepositoryProvider).isOnboardingComplete();
  }
}
