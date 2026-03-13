import 'package:hive/hive.dart';

class BudgetModel {
  const BudgetModel({
    required this.id,
    required this.monthKey,
    required this.limit,
    this.categoryId,
    this.createdAt,
  });

  final String id;
  final String monthKey;
  final String? categoryId;
  final double limit;
  final DateTime? createdAt;

  bool get isOverall => categoryId == null;

  BudgetModel copyWith({
    String? id,
    String? monthKey,
    String? categoryId,
    double? limit,
    DateTime? createdAt,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      monthKey: monthKey ?? this.monthKey,
      categoryId: categoryId ?? this.categoryId,
      limit: limit ?? this.limit,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class BudgetModelAdapter extends TypeAdapter<BudgetModel> {
  @override
  final int typeId = 2;

  @override
  BudgetModel read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var i = 0, len = reader.readByte(); i < len; i++)
        reader.readByte(): reader.read(),
    };

    return BudgetModel(
      id: fields[0] as String,
      monthKey: fields[1] as String,
      categoryId: fields[2] as String?,
      limit: fields[3] as double,
      createdAt: fields[4] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, BudgetModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.monthKey)
      ..writeByte(2)
      ..write(obj.categoryId)
      ..writeByte(3)
      ..write(obj.limit)
      ..writeByte(4)
      ..write(obj.createdAt);
  }
}
