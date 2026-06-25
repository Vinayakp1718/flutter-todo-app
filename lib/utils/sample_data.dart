import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../data/datasource/category_local_datasource.dart';
import '../data/datasource/task_local_datasource.dart';
import '../data/models/category_model.dart';
import '../data/models/task_model.dart';
import '../domain/entities/task_priority.dart';

/// Seeds default categories and sample tasks for first-time users.
class SampleData {
  SampleData._();

  static const _uuid = Uuid();

  static const personalId = 'cat_personal';
  static const workId = 'cat_work';
  static const studyId = 'cat_study';

  static Future<void> seed({
    required TaskLocalDataSource taskDataSource,
    required CategoryLocalDataSource categoryDataSource,
  }) async {
    final now = DateTime.now();

    final categories = [
      CategoryModel(
        id: personalId,
        name: 'Personal',
        colorValue: Colors.teal.value,
        iconCodePoint: Icons.person_outline.codePoint,
        isDefault: true,
      ),
      CategoryModel(
        id: workId,
        name: 'Work',
        colorValue: Colors.indigo.value,
        iconCodePoint: Icons.work_outline.codePoint,
        isDefault: true,
      ),
      CategoryModel(
        id: studyId,
        name: 'Study',
        colorValue: Colors.orange.value,
        iconCodePoint: Icons.menu_book_outlined.codePoint,
        isDefault: true,
      ),
    ];

    for (final category in categories) {
      await categoryDataSource.saveCategory(category);
    }

    final tasks = [
      TaskModel(
        id: _uuid.v4(),
        title: 'Welcome to MyToDo',
        description: 'Swipe left on a task to delete it. Tap to view details.',
        isCompleted: false,
        priorityIndex: TaskPriority.medium.index,
        categoryId: personalId,
        createdAtMillis: now.millisecondsSinceEpoch,
        updatedAtMillis: now.millisecondsSinceEpoch,
        dueDateMillis: now.add(const Duration(days: 1)).millisecondsSinceEpoch,
      ),
      TaskModel(
        id: _uuid.v4(),
        title: 'Review project proposal',
        description: 'Prepare slides for the Monday meeting.',
        isCompleted: false,
        priorityIndex: TaskPriority.high.index,
        categoryId: workId,
        createdAtMillis: now.subtract(const Duration(hours: 2)).millisecondsSinceEpoch,
        updatedAtMillis: now.subtract(const Duration(hours: 2)).millisecondsSinceEpoch,
        dueDateMillis: now.add(const Duration(days: 2)).millisecondsSinceEpoch,
      ),
      TaskModel(
        id: _uuid.v4(),
        title: 'Read Flutter documentation',
        description: 'Study Riverpod and Clean Architecture patterns.',
        isCompleted: true,
        priorityIndex: TaskPriority.low.index,
        categoryId: studyId,
        createdAtMillis: now.subtract(const Duration(days: 1)).millisecondsSinceEpoch,
        updatedAtMillis: now.millisecondsSinceEpoch,
      ),
      TaskModel(
        id: _uuid.v4(),
        title: 'Buy groceries',
        description: 'Milk, eggs, bread, and fruits.',
        isCompleted: false,
        priorityIndex: TaskPriority.medium.index,
        categoryId: personalId,
        createdAtMillis: now.subtract(const Duration(hours: 5)).millisecondsSinceEpoch,
        updatedAtMillis: now.subtract(const Duration(hours: 5)).millisecondsSinceEpoch,
        dueDateMillis: now.add(const Duration(hours: 6)).millisecondsSinceEpoch,
      ),
    ];

    for (final task in tasks) {
      await taskDataSource.saveTask(task);
    }
  }
}
