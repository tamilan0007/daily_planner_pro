import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/routine_provider.dart';
import '../models/routine_model.dart';

class WeekendPlannerScreen extends StatelessWidget {
  final bool embedded;
  const WeekendPlannerScreen({super.key, this.embedded = false});

  static const _weekend = [RoutineScope.saturday, RoutineScope.sunday];

  @override
  Widget build(BuildContext context) {
    final content = DefaultTabController(
      length: _weekend.length,
      child: Column(
        children: [
          const TabBar(tabs: [Tab(text: 'Saturday'), Tab(text: 'Sunday')]),
          Expanded(
            child: TabBarView(
              children: _weekend.map((scope) => _WeekendDayView(scope: scope)).toList(),
            ),
          ),
        ],
      ),
    );

    if (embedded) return content;
    return Scaffold(appBar: AppBar(title: const Text('Weekend Planner')), body: content);
  }
}

class _WeekendDayView extends StatefulWidget {
  final RoutineScope scope;
  const _WeekendDayView({required this.scope});

  @override
  State<_WeekendDayView> createState() => _WeekendDayViewState();
}

class _WeekendDayViewState extends State<_WeekendDayView> {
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
                  decoration: const InputDecoration(hintText: 'e.g. Laundry, Grocery Shopping...'),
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
