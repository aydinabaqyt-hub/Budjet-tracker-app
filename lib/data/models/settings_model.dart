import 'package:flutter/material.dart';

class SettingsModel {
  const SettingsModel({
    required this.currencyCode,
    required this.themeMode,
    required this.notificationsEnabled,
    required this.reminderHour,
    required this.reminderMinute,
  });

  factory SettingsModel.defaults() {
    return const SettingsModel(
      currencyCode: 'KZT',
      themeMode: ThemeMode.system,
      notificationsEnabled: true,
      reminderHour: 20,
      reminderMinute: 0,
    );
  }

  final String currencyCode;
  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final int reminderHour;
  final int reminderMinute;

  SettingsModel copyWith({
    String? currencyCode,
    ThemeMode? themeMode,
    bool? notificationsEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return SettingsModel(
      currencyCode: currencyCode ?? this.currencyCode,
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }
}
