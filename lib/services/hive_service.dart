import 'package:hive_flutter/hive_flutter.dart';

import '../core/constants/hive_constants.dart';
import '../core/logging/app_logger.dart';
import '../data/datasource/category_local_datasource.dart';
import '../data/datasource/task_local_datasource.dart';
import '../utils/sample_data.dart';

/// Initializes Hive and loads sample data on first launch.
class HiveService {
  HiveService._();

  static Box? _settingsBox;

  static Future<void> init() async {
    AppLogger.info('Initializing Hive...');
    await Hive.initFlutter();

    final tasksBox = await openTasksBox();
    final categoriesBox = await openCategoriesBox();
    _settingsBox = await Hive.openBox(HiveConstants.settingsBox);

    final sampleLoaded =
        _settingsBox!.get(HiveConstants.sampleDataLoadedKey, defaultValue: false)
            as bool;

    if (!sampleLoaded) {
      AppLogger.info('Loading sample data...');
      await SampleData.seed(
        taskDataSource: TaskLocalDataSourceImpl(tasksBox),
        categoryDataSource: CategoryLocalDataSourceImpl(categoriesBox),
      );
      await _settingsBox!.put(HiveConstants.sampleDataLoadedKey, true);
    }

    AppLogger.info('Hive initialized successfully.');
  }
}
