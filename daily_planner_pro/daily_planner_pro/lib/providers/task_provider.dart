import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../database/hive_boxes.dart';
import '../models/task_model.dart';
import '../services/notification_service.dart';

enum TaskFilter {
  today,
  tomorrow,
  thisWeek,
  thisMonth,
  completed,
  pending,
  highPriority,
  all,
}

class TaskProvider extends ChangeNotifier {
  final Box<TaskModel> _box = Hive.box<TaskModel>(HiveBoxes.tasks);
  final _uuid = const Uuid();

  List<TaskModel> get allTasks => _box.values.toList();

  TaskProvider() {
    NotificationService.onActionTapped = _handleNotificationAction;
    _autoMarkMissed();
  }

  // ---------------------------------------------------------------------
  // CRUD
  // ---------------------------------------------------------------------

  Future<TaskModel> addTask(TaskModel task) async {
    await _box.put(task.id, task);
    await _scheduleIfNeeded(task);
    notifyListeners();
    return task;
  }

  Future<void> updateTask(TaskModel task) async {
    await task.save();
    await _scheduleIfNeeded(task);
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    final task = _box.get(id);
    if (task != null) {
      await NotificationService.instance
          .cancel(NotificationService.idFromTaskId(id));
      await _box.delete(id);
      notifyListeners();
    }
  }

  /// Returns a snapshot so callers (e.g. swipe-to-delete) can offer Undo.
  TaskModel? snapshot(String id) => _box.get(id);

  Future<void> restoreTask(TaskModel task) async {
    await _box.put(task.id, task);
    await _scheduleIfNeeded(task);
    notifyListeners();
  }

  TaskModel newEmptyTask({required String categoryId, required DateTime date}) {
    return TaskModel(id: _uuid.v4(), name: '', categoryId: categoryId, date: date);
  }

  // ---------------------------------------------------------------------
  // Status transitions
  // ---------------------------------------------------------------------

  Future<void> markComplete(String id) async {
    final task = _box.get(id);
    if (task == null) return;
    task.status = TaskStatus.completed;
    await task.save();
    await NotificationService.instance
        .cancel(NotificationService.idFromTaskId(id));
    await NotificationService.instance.vibrate(pattern: [0, 150]);
    notifyListeners();
  }

  Future<void> markPending(String id) async {
    final task = _box.get(id);
    if (task == null) return;
    task.status = TaskStatus.pending;
    await task.save();
    notifyListeners();
  }

  Future<void> markCancelled(String id) async {
    final task = _box.get(id);
    if (task == null) return;
    task.status = TaskStatus.cancelled;
    await task.save();
    await NotificationService.instance
        .cancel(NotificationService.idFromTaskId(id));
    notifyListeners();
  }

  Future<void> togglePin(String id) async {
    final task = _box.get(id);
    if (task == null) return;
    task.isPinned = !task.isPinned;
    await task.save();
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    final task = _box.get(id);
    if (task == null) return;
    task.isFavorite = !task.isFavorite;
    await task.save();
    notifyListeners();
  }

  Future<void> reorder(List<TaskModel> reordered) async {
    for (var i = 0; i < reordered.length; i++) {
      reordered[i].sortOrder = i;
      await reordered[i].save();
    }
    notifyListeners();
  }

  /// Marks pending tasks whose date has fully passed as "missed". Run once
  /// on provider init; in production also re-run this via a background
  /// WorkManager task around midnight.
  void _autoMarkMissed() {
    final now = DateTime.now();
    for (final t in _box.values) {
      if (t.status == TaskStatus.pending &&
          t.date.isBefore(DateTime(now.year, now.month, now.day))) {
        t.status = TaskStatus.missed;
        t.save();
      }
    }
  }

  // ---------------------------------------------------------------------
  // Queries: dashboard / calendar / search / filter
  // ---------------------------------------------------------------------

  List<TaskModel> tasksForDate(DateTime date) {
    return allTasks.where((t) => _isSameDay(t.date, date)).toList()
      ..sort(_defaultSort);
  }

  List<TaskModel> get todayTasks => tasksForDate(DateTime.now());

  List<TaskModel> get upcomingReminders {
    final now = DateTime.now();
    return allTasks
        .where((t) =>
            t.reminderTime != null &&
            t.reminderTime!.isAfter(now) &&
            t.status == TaskStatus.pending)
        .toList()
      ..sort((a, b) => a.reminderTime!.compareTo(b.reminderTime!));
  }

  List<TaskModel> filtered(TaskFilter filter) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (filter) {
      case TaskFilter.today:
        return tasksForDate(today);
      case TaskFilter.tomorrow:
        return tasksForDate(today.add(const Duration(days: 1)));
      case TaskFilter.thisWeek:
        final weekEnd = today.add(Duration(days: 7 - today.weekday));
        return allTasks
            .where((t) => !t.date.isBefore(today) && !t.date.isAfter(weekEnd))
            .toList()
          ..sort(_defaultSort);
      case TaskFilter.thisMonth:
        return allTasks
            .where((t) => t.date.year == today.year && t.date.month == today.month)
            .toList()
          ..sort(_defaultSort);
      case TaskFilter.completed:
        return allTasks.where((t) => t.status == TaskStatus.completed).toList();
      case TaskFilter.pending:
        return allTasks.where((t) => t.status == TaskStatus.pending).toList();
      case TaskFilter.highPriority:
        return allTasks.where((t) => t.priority == TaskPriority.high).toList();
      case TaskFilter.all:
        return allTasks..sort(_defaultSort);
    }
  }

  List<TaskModel> search({
    String query = '',
    String? categoryId,
    DateTime? date,
    TaskPriority? priority,
  }) {
    return allTasks.where((t) {
      final matchesQuery = query.isEmpty ||
          t.name.toLowerCase().contains(query.toLowerCase()) ||
          t.description.toLowerCase().contains(query.toLowerCase());
      final matchesCategory = categoryId == null || t.categoryId == categoryId;
      final matchesDate = date == null || _isSameDay(t.date, date);
      final matchesPriority = priority == null || t.priority == priority;
      return matchesQuery && matchesCategory && matchesDate && matchesPriority;
    }).toList()
      ..sort(_defaultSort);
  }

  // ---------------------------------------------------------------------
  // Statistics
  // ---------------------------------------------------------------------

  Map<String, int> get statusCounts {
    final counts = {'completed': 0, 'pending': 0, 'missed': 0, 'cancelled': 0};
    for (final t in allTasks) {
      counts[t.status.name] = (counts[t.status.name] ?? 0) + 1;
    }
    return counts;
  }

  double get productivityPercent {
    final total = allTasks.where((t) => t.status != TaskStatus.cancelled).length;
    if (total == 0) return 0;
    final done = allTasks.where((t) => t.status == TaskStatus.completed).length;
    return (done / total) * 100;
  }

  /// Completed-vs-total per day for the last 7 days (weekly progress chart).
  List<MapEntry<DateTime, double>> get weeklyProgress {
    final now = DateTime.now();
    final result = <MapEntry<DateTime, double>>[];
    for (int i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day - i);
      final dayTasks = tasksForDate(day);
      final done = dayTasks.where((t) => t.status == TaskStatus.completed).length;
      final pct = dayTasks.isEmpty ? 0.0 : (done / dayTasks.length) * 100;
      result.add(MapEntry(day, pct));
    }
    return result;
  }

  /// Completed-vs-total per week for the current month (monthly progress).
  List<MapEntry<int, double>> get monthlyProgress {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final weeks = <int, List<TaskModel>>{};
    for (final t in allTasks) {
      if (t.date.year == now.year && t.date.month == now.month) {
        final weekNum = ((t.date.day - 1) / 7).floor() + 1;
        weeks.putIfAbsent(weekNum, () => []).add(t);
      }
    }
    final totalWeeks = (daysInMonth / 7).ceil();
    return List.generate(totalWeeks, (i) {
      final weekTasks = weeks[i + 1] ?? [];
      final done = weekTasks.where((t) => t.status == TaskStatus.completed).length;
      final pct = weekTasks.isEmpty ? 0.0 : (done / weekTasks.length) * 100;
      return MapEntry(i + 1, pct);
    });
  }

  // ---------------------------------------------------------------------
  // Backup / restore
  // ---------------------------------------------------------------------

  String exportJson() {
    final list = allTasks.map((t) => t.toJson()).toList();
    return jsonEncode({'version': 1, 'tasks': list});
  }

  Future<int> importJson(String jsonStr) async {
    final data = jsonDecode(jsonStr) as Map<String, dynamic>;
    final list = (data['tasks'] as List<dynamic>);
    for (final item in list) {
      final task = TaskModel.fromJson(item as Map<String, dynamic>);
      await _box.put(task.id, task);
      await _scheduleIfNeeded(task);
    }
    notifyListeners();
    return list.length;
  }

  // ---------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------

  Future<void> _scheduleIfNeeded(TaskModel task) async {
    if (task.reminderTime == null || task.status != TaskStatus.pending) {
      await NotificationService.instance
          .cancel(NotificationService.idFromTaskId(task.id));
      return;
    }
    if (task.reminderTime!.isBefore(DateTime.now())) return;

    DateTimeComponents? match;
    switch (task.repeat) {
      case RepeatType.daily:
      case RepeatType.weekdays:
      case RepeatType.weekends:
        match = DateTimeComponents.time;
        break;
      case RepeatType.weekly:
        match = DateTimeComponents.dayOfWeekAndTime;
        break;
      case RepeatType.monthly:
        match = DateTimeComponents.dayOfMonthAndTime;
        break;
      case RepeatType.yearly:
        match = DateTimeComponents.dateAndTime;
        break;
      default:
        match = null;
    }

    await NotificationService.instance.scheduleReminder(
      notificationId: NotificationService.idFromTaskId(task.id),
      taskId: task.id,
      title: task.name,
      body: task.description.isEmpty ? 'Reminder' : task.description,
      scheduledTime: task.reminderTime!,
      matchComponents: match,
    );
  }

  void _handleNotificationAction(String taskId, String action) {
    switch (action) {
      case 'mark_complete':
        markComplete(taskId);
        break;
      case 'snooze_5':
        _snooze(taskId, const Duration(minutes: 5));
        break;
      case 'snooze_10':
        _snooze(taskId, const Duration(minutes: 10));
        break;
      case 'snooze_15':
        _snooze(taskId, const Duration(minutes: 15));
        break;
      default:
        break; // plain tap -> just opens the app
    }
  }

  Future<void> _snooze(String taskId, Duration by) async {
    final task = _box.get(taskId);
    if (task == null) return;
    task.reminderTime = DateTime.now().add(by);
    await task.save();
    await _scheduleIfNeeded(task);
  }

  int _defaultSort(TaskModel a, TaskModel b) {
    if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
    final priorityCompare = a.priority.index.compareTo(b.priority.index);
    if (priorityCompare != 0) return priorityCompare;
    return a.sortOrder.compareTo(b.sortOrder);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
