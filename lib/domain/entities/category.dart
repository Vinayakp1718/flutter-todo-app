/// Category entity for organizing tasks.
class Category {
  const Category({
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

  Category copyWith({
    String? id,
    String? name,
    int? colorValue,
    int? iconCodePoint,
    bool? isDefault,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
