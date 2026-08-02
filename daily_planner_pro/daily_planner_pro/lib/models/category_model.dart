import 'package:hive/hive.dart';

part 'category_model.g.dart';

@HiveType(typeId: 5)
class CategoryModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int colorValue; // ARGB int, so it can be stored in Hive directly

  @HiveField(3)
  int iconCodePoint; // Icons.xxx.codePoint

  @HiveField(4)
  bool isCustom;

  CategoryModel({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.iconCodePoint,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorValue': colorValue,
        'iconCodePoint': iconCodePoint,
        'isCustom': isCustom,
      };

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'],
        name: json['name'],
        colorValue: json['colorValue'],
        iconCodePoint: json['iconCodePoint'],
        isCustom: json['isCustom'] ?? false,
      );
}

/// Default categories seeded on first launch.
/// Icon code points reference Material Icons; see utils/default_categories.dart
class DefaultCategoryData {
  final String name;
  final int colorValue;
  final int iconCodePoint;
  const DefaultCategoryData(this.name, this.colorValue, this.iconCodePoint);
}
