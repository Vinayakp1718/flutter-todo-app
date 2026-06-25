import 'package:hive/hive.dart';

import '../../domain/entities/category.dart';

/// Hive persistence model for [Category].
class CategoryModel {
  CategoryModel({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.iconCodePoint,
    this.isDefault = false,
  });

  final String id;
  final String name;
  final int colorValue;
  final int iconCodePoint;
  final bool isDefault;

  Category toEntity() {
    return Category(
      id: id,
      name: name,
      colorValue: colorValue,
      iconCodePoint: iconCodePoint,
      isDefault: isDefault,
    );
  }

  factory CategoryModel.fromEntity(Category category) {
    return CategoryModel(
      id: category.id,
      name: category.name,
      colorValue: category.colorValue,
      iconCodePoint: category.iconCodePoint,
      isDefault: category.isDefault,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'colorValue': colorValue,
        'iconCodePoint': iconCodePoint,
        'isDefault': isDefault,
      };

  factory CategoryModel.fromMap(Map<dynamic, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      colorValue: map['colorValue'] as int,
      iconCodePoint: map['iconCodePoint'] as int,
      isDefault: map['isDefault'] as bool? ?? false,
    );
  }
}

class CategoryModelAdapter extends TypeAdapter<CategoryModel> {
  @override
  final int typeId = 1;

  @override
  CategoryModel read(BinaryReader reader) {
    final map = Map<String, dynamic>.from(reader.readMap());
    return CategoryModel.fromMap(map);
  }

  @override
  void write(BinaryWriter writer, CategoryModel obj) {
    writer.writeMap(obj.toMap());
  }
}
