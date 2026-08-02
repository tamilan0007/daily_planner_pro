import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';

class ManageCategoriesScreen extends StatelessWidget {
  const ManageCategoriesScreen({super.key});

  static const _iconChoices = [
    Icons.star_outline,
    Icons.pets_outlined,
    Icons.book_outlined,
    Icons.music_note_outlined,
    Icons.flight_outlined,
    Icons.brush_outlined,
    Icons.sports_esports_outlined,
    Icons.restaurant_outlined,
    Icons.savings_outlined,
    Icons.spa_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Categories')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('New Category'),
        onPressed: () => _showAddDialog(context),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: categoryProvider.all.map((c) {
          final color = Color(c.colorValue);
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: color.withOpacity(0.15),
                child: Icon(IconData(c.iconCodePoint, fontFamily: 'MaterialIcons'), color: color),
              ),
              title: Text(c.name),
              subtitle: Text(c.isCustom ? 'Custom' : 'Default'),
              trailing: c.isCustom
                  ? IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => categoryProvider.deleteCategory(c.id),
                    )
                  : null,
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    Color pickedColor = Colors.indigo;
    IconData pickedIcon = _iconChoices.first;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('New Category'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Category Name')),
                const SizedBox(height: 16),
                Align(alignment: Alignment.centerLeft, child: const Text('Color')),
                const SizedBox(height: 8),
                ColorPicker(
                  pickerColor: pickedColor,
                  onColorChanged: (c) => setState(() => pickedColor = c),
                  enableAlpha: false,
                  labelTypes: const [],
                  pickerAreaHeightPercent: 0.5,
                ),
                const SizedBox(height: 16),
                Align(alignment: Alignment.centerLeft, child: const Text('Icon')),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _iconChoices.map((icon) {
                    final selected = pickedIcon == icon;
                    return GestureDetector(
                      onTap: () => setState(() => pickedIcon = icon),
                      child: CircleAvatar(
                        backgroundColor: selected ? pickedColor.withOpacity(0.3) : Colors.grey.withOpacity(0.15),
                        child: Icon(icon, color: selected ? pickedColor : Colors.grey),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                context.read<CategoryProvider>().addCustomCategory(
                      name: nameCtrl.text.trim(),
                      color: pickedColor,
                      icon: pickedIcon,
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
