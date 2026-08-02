import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../database/hive_boxes.dart';
import '../models/routine_model.dart';

class RoutineProvider extends ChangeNotifier {
  final Box<RoutineModel> _box = Hive.box<RoutineModel>(HiveBoxes.routines);
  final _uuid = const Uuid();

  List<RoutineModel> get weekdayRoutines => _box.values
      .where((r) => [
            RoutineScope.monday,
            RoutineScope.tuesday,
            RoutineScope.wednesday,
            RoutineScope.thursday,
            RoutineScope.friday,
          ].contains(r.scope))
      .toList()
    ..sort((a, b) => a.scope.index.compareTo(b.scope.index));

  List<RoutineModel> get weekendRoutines => _box.values
      .where((r) => [RoutineScope.saturday, RoutineScope.sunday].contains(r.scope))
      .toList()
    ..sort((a, b) => a.scope.index.compareTo(b.scope.index));

  List<RoutineModel> get templates =>
      _box.values.where((r) => r.scope == RoutineScope.template).toList();

  RoutineModel? forScope(RoutineScope scope) =>
      _box.values.where((r) => r.scope == scope).firstOrNull;

  Future<void> addStep(String routineId, String title, {String? time}) async {
    final routine = _box.get(routineId);
    if (routine == null) return;
    routine.steps.add(RoutineStep(title: title, time: time));
    await routine.save();
    notifyListeners();
  }

  Future<void> removeStep(String routineId, int index) async {
    final routine = _box.get(routineId);
    if (routine == null) return;
    routine.steps.removeAt(index);
    await routine.save();
    notifyListeners();
  }

  Future<void> toggleStep(String routineId, int index) async {
    final routine = _box.get(routineId);
    if (routine == null) return;
    routine.steps[index].isDone = !routine.steps[index].isDone;
    await routine.save();
    notifyListeners();
  }

  Future<void> reorderSteps(String routineId, int oldIndex, int newIndex) async {
    final routine = _box.get(routineId);
    if (routine == null) return;
    if (newIndex > oldIndex) newIndex -= 1;
    final step = routine.steps.removeAt(oldIndex);
    routine.steps.insert(newIndex, step);
    await routine.save();
    notifyListeners();
  }

  Future<RoutineModel> createTemplate(String title) async {
    final model = RoutineModel(
      id: _uuid.v4(),
      title: title,
      scope: RoutineScope.template,
    );
    await _box.put(model.id, model);
    notifyListeners();
    return model;
  }

  Future<void> deleteTemplate(String id) async {
    await _box.delete(id);
    notifyListeners();
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
