import 'package:flutter/material.dart';

import '../../domain/entities/category.dart';

/// Shared helpers for category icons and colors.
class CategoryUi {
  CategoryUi._();

  static IconData icon(Category category) {
    return IconData(category.iconCodePoint, fontFamily: 'MaterialIcons');
  }

  static IconData iconFromCodePoint(int codePoint) {
    return IconData(codePoint, fontFamily: 'MaterialIcons');
  }

  static Color color(Category category) => Color(category.colorValue);
}
