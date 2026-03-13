import 'package:hive/hive.dart';

enum FinanceTransactionType { income, expense }

class FinanceTransaction {
  const FinanceTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.walletId,
    required this.categoryId,
    required this.date,
    this.note = '',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final double amount;
  final FinanceTransactionType type;
  final String walletId;
  final String categoryId;
  final DateTime date;
  final String note;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get typeName =>
      type == FinanceTransactionType.income ? 'income' : 'expense';

  FinanceTransaction copyWith({
    String? id,
    String? title,
    double? amount,
    FinanceTransactionType? type,
    String? walletId,
    String? categoryId,
    DateTime? date,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FinanceTransaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      walletId: walletId ?? this.walletId,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class FinanceTransactionTypeAdapter extends TypeAdapter<FinanceTransactionType> {
  @override
  final int typeId = 31;

  @override
  FinanceTransactionType read(BinaryReader reader) {
    return FinanceTransactionType.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, FinanceTransactionType obj) {
    writer.writeByte(obj.index);
  }
}

class FinanceTransactionAdapter extends TypeAdapter<FinanceTransaction> {
  @override
  final int typeId = 30;

  @override
  FinanceTransaction read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var i = 0, len = reader.readByte(); i < len; i++)
        reader.readByte(): reader.read(),
    };

    return FinanceTransaction(
      id: fields[0] as String,
      title: fields[1] as String,
      amount: fields[2] as double,
      type: fields[3] as FinanceTransactionType,
      walletId: fields[4] as String,
      categoryId: fields[5] as String,
      date: fields[6] as DateTime,
      note: fields[7] as String? ?? '',
      createdAt: fields[8] as DateTime?,
      updatedAt: fields[9] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, FinanceTransaction obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.walletId)
      ..writeByte(5)
      ..write(obj.categoryId)
      ..writeByte(6)
      ..write(obj.date)
      ..writeByte(7)
      ..write(obj.note)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.updatedAt);
  }
}
