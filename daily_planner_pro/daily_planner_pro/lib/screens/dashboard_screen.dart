import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';
import '../widgets/task_tile.dart';
import 'add_task_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final today = taskProvider.todayTasks;
    final completed = today.where((t) => t.status == TaskStatus.completed).length;
    final progress = today.isEmpty ? 0.0 : completed / today.length;
    final reminders = taskProvider.upcomingReminders.take(3).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Planner Pro')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTaskScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(_greeting(), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now()),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.outline)),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Today's Progress", style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(value: progress, minHeight: 10),
                          ),
                          const SizedBox(height: 8),
                          Text('$completed of ${today.length} tasks completed'),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Text('${(progress * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (reminders.isNotEmpty) ...[
              Text('Upcoming Reminders', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...reminders.map((t) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.alarm),
                      title: Text(t.name),
                      subtitle: Text(DateFormat('MMM d, hh:mm a').format(t.reminderTime!)),
                    ),
                  )),
              const SizedBox(height: 24),
            ],
            Text("Today's Tasks", style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            if (today.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text('No tasks yet — tap + to add one', style: TextStyle(color: Theme.of(context).colorScheme.outline)),
                ),
              )
            else
              ...today.map((t) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TaskTile(
                      task: t,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddTaskScreen(existing: t))),
                    ),
                  )),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
