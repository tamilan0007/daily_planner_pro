import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../widgets/task_tile.dart';
import 'add_task_screen.dart';
import 'weekday_planner_screen.dart';
import 'weekend_planner_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _searchCtrl = TextEditingController();
  TaskFilter _filter = TaskFilter.all;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All Tasks'),
            Tab(text: 'Weekdays'),
            Tab(text: 'Weekends'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _allTasksTab(),
          const WeekdayPlannerScreen(embedded: true),
          const WeekendPlannerScreen(embedded: true),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTaskScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _allTasksTab() {
    final provider = context.watch<TaskProvider>();
    final query = _searchCtrl.text;
    final results = query.isNotEmpty ? provider.search(query: query) : provider.filtered(_filter);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Search by task, category, priority...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(_searchCtrl.clear))
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: TaskFilter.values.map((f) {
              final selected = _filter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_filterLabel(f)),
                  selected: selected,
                  onSelected: (_) => setState(() => _filter = f),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: results.isEmpty
              ? Center(child: Text('No tasks found', style: TextStyle(color: Theme.of(context).colorScheme.outline)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: results.length,
                  itemBuilder: (context, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TaskTile(
                      task: results[i],
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddTaskScreen(existing: results[i]))),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  String _filterLabel(TaskFilter f) {
    switch (f) {
      case TaskFilter.today:
        return 'Today';
      case TaskFilter.tomorrow:
        return 'Tomorrow';
      case TaskFilter.thisWeek:
        return 'This Week';
      case TaskFilter.thisMonth:
        return 'This Month';
      case TaskFilter.completed:
        return 'Completed';
      case TaskFilter.pending:
        return 'Pending';
      case TaskFilter.highPriority:
        return 'High Priority';
      case TaskFilter.all:
        return 'All';
    }
  }
}
