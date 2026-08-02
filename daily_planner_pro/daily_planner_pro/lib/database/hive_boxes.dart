import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';
import '../models/category_model.dart';
import '../models/routine_model.dart';
import '../utils/default_categories.dart';

/// Box name constants — keep these central so nothing typos a box name.
class HiveBoxes {
  static const String tasks = 'tasks_box';
  static const String categories = 'categories_box';
  static const String routines = 'routines_box';
  static const String settings = 'settings_box';
}

/// Registers all Hive adapters and opens all boxes. Call once in main()
/// before runApp().
Future<void> initHive() async {
  await Hive.initFlutter();

  // Enums & simple types first, then composite objects.
  Hive.registerAdapter(TaskPriorityAdapter());
  Hive.registerAdapter(TaskStatusAdapter());
  Hive.registerAdapter(RepeatTypeAdapter());
  Hive.registerAdapter(ChecklistItemAdapter());
  Hive.registerAdapter(TaskModelAdapter());
  Hive.registerAdapter(CategoryModelAdapter());
  Hive.registerAdapter(RoutineStepAdapter());
  Hive.registerAdapter(RoutineScopeAdapter());
  Hive.registerAdapter(RoutineModelAdapter());

  await Hive.openBox<TaskModel>(HiveBoxes.tasks);
  await Hive.openBox<CategoryModel>(HiveBoxes.categories);
  await Hive.openBox<RoutineModel>(HiveBoxes.routines);
  await Hive.openBox(HiveBoxes.settings);

  await _seedDefaultsIfEmpty();
}

Future<void> _seedDefaultsIfEmpty() async {
  final categoryBox = Hive.box<CategoryModel>(HiveBoxes.categories);
  if (categoryBox.isEmpty) {
    for (final c in defaultCategories) {
      final model = CategoryModel(
        id: c.name.toLowerCase().replaceAll(' ', '_'),
        name: c.name,
        colorValue: c.colorValue,
        iconCodePoint: c.iconCodePoint,
        isCustom: false,
      );
      await categoryBox.put(model.id, model);
    }
  }

  final routineBox = Hive.box<RoutineModel>(HiveBoxes.routines);
  if (routineBox.isEmpty) {
    for (final scope in [
      RoutineScope.monday,
      RoutineScope.tuesday,
      RoutineScope.wednesday,
      RoutineScope.thursday,
      RoutineScope.friday,
      RoutineScope.saturday,
      RoutineScope.sunday,
    ]) {
      final model = RoutineModel(
        id: 'routine_${scope.name}',
        title: scope.name[0].toUpperCase() + scope.name.substring(1),
        scope: scope,
        steps: [],
      );
      await routineBox.put(model.id, model);
    }
  }
}
