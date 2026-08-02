import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../providers/category_provider.dart';
import '../theme/app_theme.dart';

class TaskTile extends StatelessWidget {
  final TaskModel task;
  final VoidCallback? onTap;

  const TaskTile({super.key, required this.task, this.onTap});

  @override
  Widget build(BuildContext context) {
    final category = context.watch<CategoryProvider>().byId(task.categoryId);
    final taskProvider = context.read<TaskProvider>();
    final isDone = task.status == TaskStatus.completed;
    final categoryColor = category != null ? Color(category.colorValue) : Colors.grey;

    return Slidable(
      key: ValueKey(task.id),
      startActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (_) => taskProvider.markComplete(task.id),
            backgroundColor: StatusColors.completed,
            foregroundColor: Colors.white,
            icon: Icons.check,
            label: 'Done',
            borderRadius: BorderRadius.circular(16),
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (_) => _deleteWithUndo(context),
            backgroundColor: const Color(0xFFEF4444),
            foregroundColor: Colors.white,
            icon: Icons.delete_outline,
            label: 'Delete',
            borderRadius: BorderRadius.circular(16),
          ),
        ],
      ),
      child: Card(
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: CircleAvatar(
            backgroundColor: categoryColor.withOpacity(0.15),
            child: Icon(
              category != null ? IconData(category.iconCodePoint, fontFamily: 'MaterialIcons') : Icons.task_alt,
              color: categoryColor,
              size: 20,
            ),
          ),
          title: Text(
            task.name,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: isDone ? TextDecoration.lineThrough : null,
              color: isDone ? Theme.of(context).colorScheme.outline : null,
            ),
          ),
          subtitle: Text(
            [
              if (task.startTime != null) DateFormat('hh:mm a').format(task.startTime!),
              category?.name ?? '',
            ].where((s) => s.isNotEmpty).join(' · '),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (task.isPinned) const Icon(Icons.push_pin, size: 16),
              const SizedBox(width: 6),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: PriorityColors.of(task.priority.index),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _deleteWithUndo(BuildContext context) {
    final provider = context.read<TaskProvider>();
    final snapshot = provider.snapshot(task.id);
    provider.deleteTask(task.id);
    if (snapshot == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Task deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => provider.restoreTask(snapshot),
        ),
      ),
    );
  }
}
