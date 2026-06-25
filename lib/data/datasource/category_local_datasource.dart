import 'package:hive/hive.dart';

import '../../core/constants/hive_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../core/logging/app_logger.dart';
import '../models/category_model.dart';

/// Local Hive data source for categories.
abstract class CategoryLocalDataSource {
  Future<List<CategoryModel>> getAllCategories();
  Future<CategoryModel?> getCategoryById(String id);
  Future<void> saveCategory(CategoryModel category);
  Future<void> deleteCategory(String id);
}

class CategoryLocalDataSourceImpl implements CategoryLocalDataSource {
  CategoryLocalDataSourceImpl(this._box);

  final Box<CategoryModel> _box;

  @override
  Future<List<CategoryModel>> getAllCategories() async {
    try {
      return _box.values.toList();
    } catch (error, stackTrace) {
      AppLogger.error('Failed to read categories', error, stackTrace);
      throw const CacheException('Failed to read categories.');
    }
  }

  @override
  Future<CategoryModel?> getCategoryById(String id) async {
    try {
      return _box.get(id);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to read category $id', error, stackTrace);
      throw const CacheException('Failed to read category.');
    }
  }

  @override
  Future<void> saveCategory(CategoryModel category) async {
    try {
      await _box.put(category.id, category);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to save category', error, stackTrace);
      throw const CacheException('Failed to save category.');
    }
  }

  @override
  Future<void> deleteCategory(String id) async {
    try {
      await _box.delete(id);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to delete category $id', error, stackTrace);
      throw const CacheException('Failed to delete category.');
    }
  }
}

Future<Box<CategoryModel>> openCategoriesBox() async {
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(CategoryModelAdapter());
  }
  return Hive.openBox<CategoryModel>(HiveConstants.categoriesBox);
}
