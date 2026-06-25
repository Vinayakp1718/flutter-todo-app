import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../utils/category_ui.dart';
import '../../providers/dependency_providers.dart';
import '../../providers/task_form_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final settingsState = ref.watch(settingsViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: EdgeInsets.all(context.isTablet ? 32 : 16),
        children: [
          Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                RadioListTile<ThemeMode>(
                  title: const Text('Light Mode'),
                  value: ThemeMode.light,
                  groupValue: themeMode,
                  onChanged: (mode) {
                    if (mode != null) {
                      ref.read(themeModeProvider.notifier).setThemeMode(mode);
                    }
                  },
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Dark Mode'),
                  value: ThemeMode.dark,
                  groupValue: themeMode,
                  onChanged: (mode) {
                    if (mode != null) {
                      ref.read(themeModeProvider.notifier).setThemeMode(mode);
                    }
                  },
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('System Default'),
                  value: ThemeMode.system,
                  groupValue: themeMode,
                  onChanged: (mode) {
                    if (mode != null) {
                      ref.read(themeModeProvider.notifier).setThemeMode(mode);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Categories', style: Theme.of(context).textTheme.titleMedium),
              IconButton(
                icon: const Icon(Icons.add),
                tooltip: 'Add custom category',
                onPressed: () => _showAddCategoryDialog(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 8),
          categoriesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Text(error.toString()),
            data: (categories) => Card(
              child: Column(
                children: categories.map((category) {
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color(category.colorValue).withValues(alpha: 0.2),
                      child: Icon(
                        CategoryUi.icon(category),
                        color: Color(category.colorValue),
                      ),
                    ),
                    title: Text(category.name),
                    subtitle: category.isDefault
                        ? const Text('Default category')
                        : const Text('Custom category'),
                    trailing: category.isDefault
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: settingsState.isLoading
                                ? null
                                : () => ref
                                    .read(settingsViewModelProvider.notifier)
                                    .deleteCategory(category.id),
                          ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('About', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('MyToDo'),
              subtitle: Text('Production-ready Todo app\nClean Architecture • Riverpod • Hive'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddCategoryDialog(BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController();
    var selectedColor = Colors.deepPurple.value;
    var selectedIcon = Icons.label_outline.codePoint;

    final created = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Category name'),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                Colors.teal,
                Colors.indigo,
                Colors.orange,
                Colors.pink,
                Colors.cyan,
              ]
                  .map(
                    (color) => GestureDetector(
                      onTap: () => selectedColor = color.value,
                      child: CircleAvatar(backgroundColor: color, radius: 16),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (created == true && context.mounted) {
      final success = await ref.read(settingsViewModelProvider.notifier).addCategory(
            nameController.text,
            selectedColor,
            selectedIcon,
          );
      if (success && context.mounted) {
        context.showSnack('Category created.');
        ref.invalidate(categoriesProvider);
      }
    }

    nameController.dispose();
  }
}
