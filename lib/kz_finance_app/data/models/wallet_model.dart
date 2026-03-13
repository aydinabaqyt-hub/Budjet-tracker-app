import 'package:hive/hive.dart';

class FinanceWallet {
  const FinanceWallet({
    required this.id,
    required this.name,
    required this.balance,
    required this.iconKey,
    required this.colorValue,
  });

  final String id;
  final String name;
  final double balance;
  final String iconKey;
  final int colorValue;

  FinanceWallet copyWith({
    String? id,
    String? name,
    double? balance,
    String? iconKey,
    int? colorValue,
  }) {
    return FinanceWallet(
      id: id ?? this.id,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
    );
  }
}

class FinanceWalletAdapter extends TypeAdapter<FinanceWallet> {
  @override
  final int typeId = 32;

  @override
  FinanceWallet read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var i = 0, len = reader.readByte(); i < len; i++)
        reader.readByte(): reader.read(),
    };

    return FinanceWallet(
      id: fields[0] as String,
      name: fields[1] as String,
      balance: fields[2] as double,
      iconKey: fields[3] as String,
      colorValue: fields[4] as int,
    );
  }

  @override
  void write(BinaryWriter writer, FinanceWallet obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.balance)
      ..writeByte(3)
      ..write(obj.iconKey)
      ..writeByte(4)
      ..write(obj.colorValue);
  }
}
