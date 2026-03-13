import 'package:hive/hive.dart';

class FinanceSettings {
  const FinanceSettings({
    required this.id,
    required this.onboardingCompleted,
    required this.currency,
    required this.dailyNotifications,
    required this.tipsNotifications,
    required this.debtsEnabled,
    this.accountName,
    this.accountEmail,
    this.accountPassword,
    this.accountSignedIn = false,
  });

  factory FinanceSettings.defaults() {
    return const FinanceSettings(
      id: 'primary',
      onboardingCompleted: false,
      currency: 'Қазақстан теңгесі (₸)',
      dailyNotifications: true,
      tipsNotifications: true,
      debtsEnabled: false,
      accountSignedIn: false,
    );
  }

  final String id;
  final bool onboardingCompleted;
  final String currency;
  final bool dailyNotifications;
  final bool tipsNotifications;
  final bool debtsEnabled;
  final String? accountName;
  final String? accountEmail;
  final String? accountPassword;
  final bool accountSignedIn;

  bool get hasAccount =>
      accountEmail != null && accountEmail!.trim().isNotEmpty;

  FinanceSettings copyWith({
    String? id,
    bool? onboardingCompleted,
    String? currency,
    bool? dailyNotifications,
    bool? tipsNotifications,
    bool? debtsEnabled,
    String? accountName,
    String? accountEmail,
    String? accountPassword,
    bool? accountSignedIn,
    bool clearAccountName = false,
    bool clearAccountEmail = false,
    bool clearAccountPassword = false,
  }) {
    return FinanceSettings(
      id: id ?? this.id,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      currency: currency ?? this.currency,
      dailyNotifications: dailyNotifications ?? this.dailyNotifications,
      tipsNotifications: tipsNotifications ?? this.tipsNotifications,
      debtsEnabled: debtsEnabled ?? this.debtsEnabled,
      accountName: clearAccountName ? null : (accountName ?? this.accountName),
      accountEmail: clearAccountEmail
          ? null
          : (accountEmail ?? this.accountEmail),
      accountPassword: clearAccountPassword
          ? null
          : (accountPassword ?? this.accountPassword),
      accountSignedIn: accountSignedIn ?? this.accountSignedIn,
    );
  }
}

class FinanceSettingsAdapter extends TypeAdapter<FinanceSettings> {
  @override
  final int typeId = 35;

  @override
  FinanceSettings read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var i = 0, len = reader.readByte(); i < len; i++)
        reader.readByte(): reader.read(),
    };

    return FinanceSettings(
      id: fields[0] as String,
      onboardingCompleted: fields[1] as bool,
      currency: fields[2] as String,
      dailyNotifications: fields[3] as bool,
      tipsNotifications: fields[4] as bool,
      debtsEnabled: fields[5] as bool? ?? false,
      accountName: fields[6] as String?,
      accountEmail: fields[7] as String?,
      accountPassword: fields[8] as String?,
      accountSignedIn: fields[9] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, FinanceSettings obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.onboardingCompleted)
      ..writeByte(2)
      ..write(obj.currency)
      ..writeByte(3)
      ..write(obj.dailyNotifications)
      ..writeByte(4)
      ..write(obj.tipsNotifications)
      ..writeByte(5)
      ..write(obj.debtsEnabled)
      ..writeByte(6)
      ..write(obj.accountName)
      ..writeByte(7)
      ..write(obj.accountEmail)
      ..writeByte(8)
      ..write(obj.accountPassword)
      ..writeByte(9)
      ..write(obj.accountSignedIn);
  }
}
