import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../database/hive_boxes.dart';
import '../models/category_model.dart';

class CategoryProvider extends ChangeNotifier {
  final Box<CategoryModel> _box = Hive.box<CategoryModel>(HiveBoxes.categories);

  List<CategoryModel> get all => _box.values.toList();

  CategoryModel? byId(String id) => _box.get(id);

  Future<void> addCustomCategory({
    required String name,
    required Color color,
    required IconData icon,
  }) async {
    final id = 'custom_${DateTime.now().millisecondsSinceEpoch}';
    final model = CategoryModel(
      id: id,
      name: name,
      colorValue: color.value,
      iconCodePoint: icon.codePoint,
      isCustom: true,
    );
    await _box.put(id, model);
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    final cat = _box.get(id);
    if (cat != null && cat.isCustom) {
      await _box.delete(id);
      notifyListeners();
    }
  }
}
