import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/routine_provider.dart';
import '../models/routine_model.dart';

class WeekdayPlannerScreen extends StatelessWidget {
  final bool embedded;
  const WeekdayPlannerScreen({super.key, this.embedded = false});

  static const _weekdays = [
    RoutineScope.monday,
    RoutineScope.tuesday,
    RoutineScope.wednesday,
    RoutineScope.thursday,
    RoutineScope.friday,
  ];

  @override
  Widget build(BuildContext context) {
    final content = DefaultTabController(
      length: _weekdays.length,
      child: Column(
        children: [
          const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Mon'),
              Tab(text: 'Tue'),
              Tab(text: 'Wed'),
              Tab(text: 'Thu'),
              Tab(text: 'Fri'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: _weekdays.map((scope) => _RoutineDayView(scope: scope)).toList(),
            ),
          ),
        ],
      ),
    );

    if (embedded) return content;
    return Scaffold(appBar: AppBar(title: const Text('Weekday Planner')), body: content);
  }
}

class _RoutineDayView extends StatefulWidget {
  final RoutineScope scope;
  const _RoutineDayView({required this.scope});

  @override
  State<_RoutineDayView> createState() => _RoutineDayViewState();
}

class _RoutineDayViewState extends State<_RoutineDayView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final routineProvider = context.watch<RoutineProvider>();
    final routine = routineProvider.forScope(widget.scope);
    if (routine == null) return const Center(child: CircularProgressIndicator());

    return Column(
      children: [
        Expanded(
          child: routine.steps.isEmpty
              ? Center(
                  child: Text('No routine steps yet.\nAdd one below.',
                      textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.outline)),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: routine.steps.length,
                  onReorder: (oldIndex, newIndex) =>
                      routineProvider.reorderSteps(routine.id, oldIndex, newIndex),
                  itemBuilder: (context, i) {
                    final step = routine.steps[i];
                    return Card(
                      key: ValueKey('${routine.id}_$i'),
                      child: CheckboxListTile(
                        value: step.isDone,
                        onChanged: (_) => routineProvider.toggleStep(routine.id, i),
                        title: Text(
                          step.title,
                          style: TextStyle(decoration: step.isDone ? TextDecoration.lineThrough : null),
                        ),
                        secondary: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => routineProvider.removeStep(routine.id, i),
                        ),
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(hintText: 'e.g. Exercise, MBA Class...'),
                  onSubmitted: (v) => _add(routineProvider, routine.id, v),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle),
                onPressed: () => _add(routineProvider, routine.id, _controller.text),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _add(RoutineProvider provider, String routineId, String text) {
    if (text.trim().isEmpty) return;
    provider.addStep(routineId, text.trim());
    _controller.clear();
  }
}
