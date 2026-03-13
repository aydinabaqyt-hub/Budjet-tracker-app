import 'package:hive/hive.dart';

class FinanceCategory {
  const FinanceCategory({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    this.selected = false,
    this.subCategories = const [],
  });

  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final bool selected;
  final List<String> subCategories;

  FinanceCategory copyWith({
    String? id,
    String? name,
    String? iconKey,
    int? colorValue,
    bool? selected,
    List<String>? subCategories,
  }) {
    return FinanceCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      selected: selected ?? this.selected,
      subCategories: subCategories ?? this.subCategories,
    );
  }
}

class FinanceCategoryAdapter extends TypeAdapter<FinanceCategory> {
  @override
  final int typeId = 33;

  @override
  FinanceCategory read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var i = 0, len = reader.readByte(); i < len; i++)
        reader.readByte(): reader.read(),
    };

    return FinanceCategory(
      id: fields[0] as String,
      name: fields[1] as String,
      iconKey: fields[2] as String,
      colorValue: fields[3] as int,
      selected: fields[4] as bool? ?? false,
      subCategories: (fields[5] as List?)?.cast<String>() ?? const [],
    );
  }

  @override
  void write(BinaryWriter writer, FinanceCategory obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.iconKey)
      ..writeByte(3)
      ..write(obj.colorValue)
      ..writeByte(4)
      ..write(obj.selected)
      ..writeByte(5)
      ..write(obj.subCategories);
  }
}
