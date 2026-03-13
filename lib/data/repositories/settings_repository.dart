import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../models/settings_model.dart';

class SettingsRepository {
  const SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  SettingsModel loadSettings() {
    final themeName = _prefs.getString(AppConstants.prefThemeMode) ?? 'system';
    final themeMode = ThemeMode.values.firstWhere(
      (value) => value.name == themeName,
      orElse: () => ThemeMode.system,
    );

    return SettingsModel(
      currencyCode:
          _prefs.getString(AppConstants.prefCurrency) ??
          SettingsModel.defaults().currencyCode,
      themeMode: themeMode,
      notificationsEnabled:
          _prefs.getBool(AppConstants.prefNotificationsEnabled) ??
          SettingsModel.defaults().notificationsEnabled,
      reminderHour:
          _prefs.getInt(AppConstants.prefReminderHour) ??
          SettingsModel.defaults().reminderHour,
      reminderMinute:
          _prefs.getInt(AppConstants.prefReminderMinute) ??
          SettingsModel.defaults().reminderMinute,
    );
  }

  Future<void> saveSettings(SettingsModel settings) async {
    await _prefs.setString(AppConstants.prefCurrency, settings.currencyCode);
    await _prefs.setString(AppConstants.prefThemeMode, settings.themeMode.name);
    await _prefs.setBool(
      AppConstants.prefNotificationsEnabled,
      settings.notificationsEnabled,
    );
    await _prefs.setInt(AppConstants.prefReminderHour, settings.reminderHour);
    await _prefs.setInt(
      AppConstants.prefReminderMinute,
      settings.reminderMinute,
    );
  }

  bool isOnboardingComplete() {
    return _prefs.getBool(AppConstants.prefOnboardingComplete) ?? false;
  }

  Future<void> setOnboardingComplete(bool completed) {
    return _prefs.setBool(AppConstants.prefOnboardingComplete, completed);
  }

  bool isSampleDataSeeded() {
    return _prefs.getBool(AppConstants.prefSampleDataSeeded) ?? false;
  }

  Future<void> setSampleDataSeeded(bool seeded) {
    return _prefs.setBool(AppConstants.prefSampleDataSeeded, seeded);
  }
}
