import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../providers/category_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/category_chip.dart';

class AddTaskScreen extends StatefulWidget {
  final TaskModel? existing;
  final DateTime? initialDate;

  const AddTaskScreen({super.key, this.existing, this.initialDate});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _checklistCtrl;

  String? _categoryId;
  TaskPriority _priority = TaskPriority.medium;
  late DateTime _date;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  RepeatType _repeat = RepeatType.none;
  DateTime? _reminderTime;
  List<ChecklistItem> _checklist = [];

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existing;
    _nameCtrl = TextEditingController(text: t?.name ?? '');
    _descCtrl = TextEditingController(text: t?.description ?? '');
    _notesCtrl = TextEditingController(text: t?.notes ?? '');
    _checklistCtrl = TextEditingController();
    _categoryId = t?.categoryId;
    _priority = t?.priority ?? TaskPriority.medium;
    _date = t?.date ?? widget.initialDate ?? DateTime.now();
    _startTime = t?.startTime != null ? TimeOfDay.fromDateTime(t!.startTime!) : null;
    _endTime = t?.endTime != null ? TimeOfDay.fromDateTime(t!.endTime!) : null;
    _repeat = t?.repeat ?? RepeatType.none;
    _reminderTime = t?.reminderTime;
    _checklist = List.of(t?.checklist ?? []);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _notesCtrl.dispose();
    _checklistCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoryProvider>().all;
    _categoryId ??= categories.isNotEmpty ? categories.first.id : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Task' : 'Add Task'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                context.read<TaskProvider>().deleteTask(widget.existing!.id);
                Navigator.pop(context);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Task Name', hintText: 'e.g. Finish MBA assignment'),
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _descCtrl,
            decoration: const InputDecoration(labelText: 'Description'),
            maxLines: 2,
          ),
          const SizedBox(height: 20),

          const Text('Category', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories
                .map((c) => CategoryChip(
                      category: c,
                      selected: _categoryId == c.id,
                      onTap: () => setState(() => _categoryId = c.id),
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),

          const Text('Priority', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SegmentedButton<TaskPriority>(
            segments: [
              ButtonSegment(
                value: TaskPriority.high,
                label: const Text('High'),
                icon: Icon(Icons.circle, size: 12, color: PriorityColors.of(0)),
              ),
              ButtonSegment(
                value: TaskPriority.medium,
                label: const Text('Medium'),
                icon: Icon(Icons.circle, size: 12, color: PriorityColors.of(1)),
              ),
              ButtonSegment(
                value: TaskPriority.low,
                label: const Text('Low'),
                icon: Icon(Icons.circle, size: 12, color: PriorityColors.of(2)),
              ),
            ],
            selected: {_priority},
            onSelectionChanged: (s) => setState(() => _priority = s.first),
          ),
          const SizedBox(height: 20),

          _tile(
            icon: Icons.calendar_today_outlined,
            label: 'Date',
            value: DateFormat('EEE, MMM d, yyyy').format(_date),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
              );
              if (picked != null) setState(() => _date = picked);
            },
          ),
          _tile(
            icon: Icons.access_time,
            label: 'Start Time',
            value: _startTime?.format(context) ?? 'Not set',
            onTap: () async {
              final picked = await showTimePicker(context: context, initialTime: _startTime ?? TimeOfDay.now());
              if (picked != null) setState(() => _startTime = picked);
            },
          ),
          _tile(
            icon: Icons.access_time_filled,
            label: 'End Time',
            value: _endTime?.format(context) ?? 'Not set',
            onTap: () async {
              final picked = await showTimePicker(context: context, initialTime: _endTime ?? TimeOfDay.now());
              if (picked != null) setState(() => _endTime = picked);
            },
          ),
          _tile(
            icon: Icons.repeat,
            label: 'Repeat',
            value: _repeatLabel(_repeat),
            onTap: () => _pickRepeat(context),
          ),
          _tile(
            icon: Icons.notifications_active_outlined,
            label: 'Reminder',
            value: _reminderTime != null ? DateFormat('MMM d, hh:mm a').format(_reminderTime!) : 'Not set',
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _reminderTime ?? _date,
                firstDate: DateTime.now().subtract(const Duration(days: 1)),
                lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
              );
              if (date == null || !context.mounted) return;
              final time = await showTimePicker(
                context: context,
                initialTime: _reminderTime != null ? TimeOfDay.fromDateTime(_reminderTime!) : TimeOfDay.now(),
              );
              if (time == null) return;
              setState(() => _reminderTime = DateTime(date.year, date.month, date.day, time.hour, time.minute));
            },
          ),
          const SizedBox(height: 20),

          const Text('Checklist', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ..._checklist.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            return CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: item.isDone,
              onChanged: (v) => setState(() => item.isDone = v ?? false),
              title: Text(item.title),
              secondary: IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => setState(() => _checklist.removeAt(i)),
              ),
            );
          }),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _checklistCtrl,
                  decoration: const InputDecoration(hintText: 'Add checklist item'),
                  onSubmitted: _addChecklistItem,
                ),
              ),
              IconButton(icon: const Icon(Icons.add_circle), onPressed: () => _addChecklistItem(_checklistCtrl.text)),
            ],
          ),
          const SizedBox(height: 20),

          TextField(
            controller: _notesCtrl,
            decoration: const InputDecoration(labelText: 'Notes'),
            maxLines: 3,
          ),
          const SizedBox(height: 28),

          ElevatedButton(
            onPressed: _save,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(_isEditing ? 'Save Changes' : 'Add Task', style: const TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  void _addChecklistItem(String text) {
    if (text.trim().isEmpty) return;
    setState(() {
      _checklist.add(ChecklistItem(title: text.trim()));
      _checklistCtrl.clear();
    });
  }

  Widget _tile({required IconData icon, required String label, required String value, required VoidCallback onTap}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        subtitle: Text(value),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  String _repeatLabel(RepeatType r) {
    switch (r) {
      case RepeatType.none:
        return 'Does not repeat';
      case RepeatType.daily:
        return 'Daily';
      case RepeatType.weekdays:
        return 'Weekdays (Mon-Fri)';
      case RepeatType.weekends:
        return 'Weekends (Sat-Sun)';
      case RepeatType.weekly:
        return 'Weekly';
      case RepeatType.monthly:
        return 'Monthly';
      case RepeatType.yearly:
        return 'Yearly';
      case RepeatType.custom:
        return 'Custom';
    }
  }

  Future<void> _pickRepeat(BuildContext context) async {
    final picked = await showModalBottomSheet<RepeatType>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: RepeatType.values
              .map((r) => ListTile(title: Text(_repeatLabel(r)), onTap: () => Navigator.pop(ctx, r)))
              .toList(),
        ),
      ),
    );
    if (picked != null) setState(() => _repeat = picked);
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty || _categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a task name')));
      return;
    }
    final provider = context.read<TaskProvider>();
    final startDt = _startTime != null ? DateTime(_date.year, _date.month, _date.day, _startTime!.hour, _startTime!.minute) : null;
    final endDt = _endTime != null ? DateTime(_date.year, _date.month, _date.day, _endTime!.hour, _endTime!.minute) : null;

    if (_isEditing) {
      final t = widget.existing!;
      t
        ..name = _nameCtrl.text.trim()
        ..description = _descCtrl.text.trim()
        ..categoryId = _categoryId!
        ..priority = _priority
        ..date = _date
        ..startTime = startDt
        ..endTime = endDt
        ..repeat = _repeat
        ..reminderTime = _reminderTime
        ..notes = _notesCtrl.text.trim()
        ..checklist = _checklist;
      provider.updateTask(t);
    } else {
      final task = provider.newEmptyTask(categoryId: _categoryId!, date: _date)
        ..name = _nameCtrl.text.trim()
        ..description = _descCtrl.text.trim()
        ..priority = _priority
        ..startTime = startDt
        ..endTime = endDt
        ..repeat = _repeat
        ..reminderTime = _reminderTime
        ..notes = _notesCtrl.text.trim()
        ..checklist = _checklist;
      provider.addTask(task);
    }
    Navigator.pop(context);
  }
}
