import 'package:hive/hive.dart';

part 'task_model.g.dart';

/// Priority levels for a task.
@HiveType(typeId: 0)
enum TaskPriority {
  @HiveField(0)
  high,
  @HiveField(1)
  medium,
  @HiveField(2)
  low,
}

/// Lifecycle status of a task.
@HiveType(typeId: 1)
enum TaskStatus {
  @HiveField(0)
  pending,
  @HiveField(1)
  completed,
  @HiveField(2)
  missed,
  @HiveField(3)
  cancelled,
}

/// How a task repeats.
@HiveType(typeId: 2)
enum RepeatType {
  @HiveField(0)
  none,
  @HiveField(1)
  daily,
  @HiveField(2)
  weekdays,
  @HiveField(3)
  weekends,
  @HiveField(4)
  weekly,
  @HiveField(5)
  monthly,
  @HiveField(6)
  yearly,
  @HiveField(7)
  custom,
}

/// A single checklist sub-item inside a task.
@HiveType(typeId: 3)
class ChecklistItem extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  bool isDone;

  ChecklistItem({required this.title, this.isDone = false});
}

/// Core Task entity. Stored in the `tasks` Hive box.
@HiveType(typeId: 4)
class TaskModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String description;

  @HiveField(3)
  String categoryId;

  @HiveField(4)
  TaskPriority priority;

  @HiveField(5)
  DateTime date;

  @HiveField(6)
  DateTime? startTime;

  @HiveField(7)
  DateTime? endTime;

  @HiveField(8)
  RepeatType repeat;

  @HiveField(9)
  DateTime? reminderTime;

  @HiveField(10)
  String notes;

  @HiveField(11)
  TaskStatus status;

  @HiveField(12)
  bool isPinned;

  @HiveField(13)
  bool isFavorite;

  @HiveField(14)
  List<ChecklistItem> checklist;

  @HiveField(15)
  int sortOrder;

  @HiveField(16)
  DateTime createdAt;

  TaskModel({
    required this.id,
    required this.name,
    this.description = '',
    required this.categoryId,
    this.priority = TaskPriority.medium,
    required this.date,
    this.startTime,
    this.endTime,
    this.repeat = RepeatType.none,
    this.reminderTime,
    this.notes = '',
    this.status = TaskStatus.pending,
    this.isPinned = false,
    this.isFavorite = false,
    List<ChecklistItem>? checklist,
    this.sortOrder = 0,
    DateTime? createdAt,
  })  : checklist = checklist ?? [],
        createdAt = createdAt ?? DateTime.now();

  bool get isOverdue =>
      status == TaskStatus.pending &&
      date.isBefore(DateTime.now().subtract(const Duration(days: 1)).copyWith(
          hour: 23, minute: 59));

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'categoryId': categoryId,
        'priority': priority.index,
        'date': date.toIso8601String(),
        'startTime': startTime?.toIso8601String(),
        'endTime': endTime?.toIso8601String(),
        'repeat': repeat.index,
        'reminderTime': reminderTime?.toIso8601String(),
        'notes': notes,
        'status': status.index,
        'isPinned': isPinned,
        'isFavorite': isFavorite,
        'checklist':
            checklist.map((c) => {'title': c.title, 'isDone': c.isDone}).toList(),
        'sortOrder': sortOrder,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id'],
        name: json['name'],
        description: json['description'] ?? '',
        categoryId: json['categoryId'],
        priority: TaskPriority.values[json['priority'] ?? 1],
        date: DateTime.parse(json['date']),
        startTime:
            json['startTime'] != null ? DateTime.parse(json['startTime']) : null,
        endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
        repeat: RepeatType.values[json['repeat'] ?? 0],
        reminderTime: json['reminderTime'] != null
            ? DateTime.parse(json['reminderTime'])
            : null,
        notes: json['notes'] ?? '',
        status: TaskStatus.values[json['status'] ?? 0],
        isPinned: json['isPinned'] ?? false,
        isFavorite: json['isFavorite'] ?? false,
        checklist: (json['checklist'] as List<dynamic>? ?? [])
            .map((c) => ChecklistItem(title: c['title'], isDone: c['isDone']))
            .toList(),
        sortOrder: json['sortOrder'] ?? 0,
        createdAt: DateTime.parse(json['createdAt']),
      );
}

extension DateTimeCopyWith on DateTime {
  DateTime copyWith({int? hour, int? minute}) => DateTime(
        year,
        month,
        day,
        hour ?? this.hour,
        minute ?? this.minute,
      );
}
