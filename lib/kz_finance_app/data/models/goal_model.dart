import 'package:hive/hive.dart';

class FinanceGoal {
  const FinanceGoal({
    required this.id,
    required this.title,
    this.selected = false,
  });

  final String id;
  final String title;
  final bool selected;

  FinanceGoal copyWith({
    String? id,
    String? title,
    bool? selected,
  }) {
    return FinanceGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      selected: selected ?? this.selected,
    );
  }
}

class FinanceGoalAdapter extends TypeAdapter<FinanceGoal> {
  @override
  final int typeId = 34;

  @override
  FinanceGoal read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var i = 0, len = reader.readByte(); i < len; i++)
        reader.readByte(): reader.read(),
    };

    return FinanceGoal(
      id: fields[0] as String,
      title: fields[1] as String,
      selected: fields[2] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, FinanceGoal obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.selected);
  }
}
