import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/task_tile.dart';
import 'add_task_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final dayTasks = taskProvider.tasksForDate(_selectedDay);

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddTaskScreen(initialDate: _selectedDay)),
        ),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: TableCalendar<TaskModel>(
              firstDay: DateTime.now().subtract(const Duration(days: 365)),
              lastDay: DateTime.now().add(const Duration(days: 365 * 2)),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
              eventLoader: (day) => taskProvider.tasksForDate(day),
              onDaySelected: (selected, focused) {
                setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                });
              },
              calendarStyle: const CalendarStyle(outsideDaysVisible: false),
              calendarBuilders: CalendarBuilders(
                markerBuilder: (context, day, tasks) {
                  if (tasks.isEmpty) return null;
                  final hasOverdue = tasks.any((t) => t.isOverdue);
                  final allCompleted = tasks.every((t) => t.status == TaskStatus.completed);
                  final isToday = isSameDay(day, DateTime.now());
                  Color color;
                  if (hasOverdue) {
                    color = StatusColors.overdue;
                  } else if (allCompleted) {
                    color = StatusColors.completed;
                  } else if (isToday) {
                    color = StatusColors.today;
                  } else {
                    color = Theme.of(context).colorScheme.primary;
                  }
                  return Positioned(
                    bottom: 4,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _legendDot(StatusColors.completed, 'Completed'),
                const SizedBox(width: 12),
                _legendDot(StatusColors.overdue, 'Overdue'),
                const SizedBox(width: 12),
                _legendDot(StatusColors.today, 'Today'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: dayTasks.isEmpty
                ? Center(child: Text('No tasks on this day', style: TextStyle(color: Theme.of(context).colorScheme.outline)))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                    itemCount: dayTasks.length,
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TaskTile(
                        task: dayTasks[i],
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddTaskScreen(existing: dayTasks[i]))),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
