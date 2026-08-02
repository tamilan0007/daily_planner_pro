import 'package:hive/hive.dart';

part 'routine_model.g.dart';

/// A single step inside a routine (e.g. "Exercise" inside "Morning Routine").
@HiveType(typeId: 6)
class RoutineStep extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String? time; // free-text or "HH:mm", kept simple for a routine template

  @HiveField(2)
  bool isDone;

  RoutineStep({required this.title, this.time, this.isDone = false});
}

/// weekday (Mon-Fri), weekend (Sat-Sun), or a custom reusable template
/// (Morning Routine, Work Routine, Night Routine, etc).
@HiveType(typeId: 7)
enum RoutineScope {
  @HiveField(0)
  monday,
  @HiveField(1)
  tuesday,
  @HiveField(2)
  wednesday,
  @HiveField(3)
  thursday,
  @HiveField(4)
  friday,
  @HiveField(5)
  saturday,
  @HiveField(6)
  sunday,
  @HiveField(7)
  template, // a standalone reusable template not tied to a weekday
}

@HiveType(typeId: 8)
class RoutineModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title; // e.g. "Monday", "Morning Routine"

  @HiveField(2)
  RoutineScope scope;

  @HiveField(3)
  List<RoutineStep> steps;

  RoutineModel({
    required this.id,
    required this.title,
    required this.scope,
    List<RoutineStep>? steps,
  }) : steps = steps ?? [];
}
