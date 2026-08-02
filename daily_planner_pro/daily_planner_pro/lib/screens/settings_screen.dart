import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/settings_provider.dart';
import '../providers/task_provider.dart';
import '../providers/category_provider.dart';
import 'manage_categories_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final taskProvider = context.read<TaskProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          _sectionHeader(context, 'Appearance'),
          RadioListTile<ThemeMode>(
            title: const Text('Light Mode'),
            value: ThemeMode.light,
            groupValue: settings.themeMode,
            onChanged: (v) => settings.setThemeMode(v!),
          ),
          RadioListTile<ThemeMode>(
            title: const Text('Dark Mode'),
            value: ThemeMode.dark,
            groupValue: settings.themeMode,
            onChanged: (v) => settings.setThemeMode(v!),
          ),
          RadioListTile<ThemeMode>(
            title: const Text('System Default'),
            value: ThemeMode.system,
            groupValue: settings.themeMode,
            onChanged: (v) => settings.setThemeMode(v!),
          ),
          const Divider(),
          _sectionHeader(context, 'Notifications'),
          SwitchListTile(
            title: const Text('Vibration'),
            value: settings.vibrationEnabled,
            onChanged: settings.setVibrationEnabled,
          ),
          ListTile(
            title: const Text('Reminder Volume'),
            subtitle: Slider(
              value: settings.reminderVolume,
              onChanged: settings.setReminderVolume,
            ),
          ),
          ListTile(
            title: const Text('Notification Sound'),
            subtitle: Text(settings.notificationSound),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickSound(context, settings),
          ),
          const Divider(),
          _sectionHeader(context, 'General'),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Manage Categories'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageCategoriesScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Language'),
            subtitle: Text(settings.language),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickLanguage(context, settings),
          ),
          const Divider(),
          _sectionHeader(context, 'Backup & Restore'),
          ListTile(
            leading: const Icon(Icons.upload_outlined),
            title: const Text('Export Backup (JSON)'),
            subtitle: const Text('Save all tasks to a shareable file'),
            onTap: () => _exportBackup(context, taskProvider),
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('Import Backup'),
            subtitle: const Text('Restore tasks from a JSON file'),
            onTap: () => _importBackup(context, taskProvider),
          ),
          const Divider(),
          _sectionHeader(context, 'About'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Daily Planner Pro'),
            subtitle: Text('Version 1.0.0 · Offline-first · Made with Flutter'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(text, style: TextStyle(fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary)),
      );

  Future<void> _pickSound(BuildContext context, SettingsProvider settings) async {
    final options = ['default', 'chime', 'bell', 'digital'];
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((o) => ListTile(title: Text(o), onTap: () => Navigator.pop(ctx, o))).toList(),
        ),
      ),
    );
    if (picked != null) settings.setNotificationSound(picked);
  }

  Future<void> _pickLanguage(BuildContext context, SettingsProvider settings) async {
    final options = ['English', 'Tamil', 'Hindi'];
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((o) => ListTile(title: Text(o), onTap: () => Navigator.pop(ctx, o))).toList(),
        ),
      ),
    );
    if (picked != null) settings.setLanguage(picked);
  }

  Future<void> _exportBackup(BuildContext context, TaskProvider provider) async {
    final json = provider.exportJson();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/daily_planner_backup_${DateTime.now().millisecondsSinceEpoch}.json');
    await file.writeAsString(json);
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], text: 'Daily Planner Pro backup'));
  }

  Future<void> _importBackup(BuildContext context, TaskProvider provider) async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    if (result == null || result.files.single.path == null) return;
    final file = File(result.files.single.path!);
    final content = await file.readAsString();
    final count = await provider.importJson(content);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Imported $count tasks')));
    }
  }
}
