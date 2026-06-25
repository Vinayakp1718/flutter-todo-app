import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasource/category_local_datasource.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._localDataSource);

  final CategoryLocalDataSource _localDataSource;

  @override
  Future<List<Category>> getCategories() async {
    try {
      final models = await _localDataSource.getAllCategories();
      return models.map((m) => m.toEntity()).toList();
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<Category> createCategory(Category category) async {
    try {
      final model = CategoryModel.fromEntity(category);
      await _localDataSource.saveCategory(model);
      return category;
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<void> deleteCategory(String id) async {
    try {
      await _localDataSource.deleteCategory(id);
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<Category?> getCategoryById(String id) async {
    try {
      final model = await _localDataSource.getCategoryById(id);
      return model?.toEntity();
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }
}
