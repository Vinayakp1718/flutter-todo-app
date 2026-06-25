import 'package:flutter/material.dart';

import '../../domain/entities/category.dart';
import '../../utils/category_ui.dart';

class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategorySelected,
  });

  final List<Category> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All Categories'),
              selected: selectedCategoryId == null,
              onSelected: (_) => onCategorySelected(null),
            ),
          ),
          ...categories.map(
            (category) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: Icon(
                  CategoryUi.icon(category),
                  size: 18,
                  color: Color(category.colorValue),
                ),
                label: Text(category.name),
                selected: selectedCategoryId == category.id,
                onSelected: (_) => onCategorySelected(category.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
