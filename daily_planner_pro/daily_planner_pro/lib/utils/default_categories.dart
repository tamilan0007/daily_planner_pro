import 'package:flutter/material.dart';
import '../models/category_model.dart';

/// Seeded once on first app launch. Colors chosen for both light/dark
/// contrast; icons are standard Material Icons so no extra asset is needed.
final List<DefaultCategoryData> defaultCategories = [
  DefaultCategoryData('Work', 0xFF3B82F6, Icons.work_outline.codePoint),
  DefaultCategoryData('Study', 0xFF8B5CF6, Icons.menu_book_outlined.codePoint),
  DefaultCategoryData('MBA', 0xFF6366F1, Icons.school_outlined.codePoint),
  DefaultCategoryData(
      'HR Internship', 0xFF14B8A6, Icons.badge_outlined.codePoint),
  DefaultCategoryData('Personal', 0xFFF59E0B, Icons.person_outline.codePoint),
  DefaultCategoryData('Health', 0xFFEF4444, Icons.favorite_outline.codePoint),
  DefaultCategoryData(
      'Exercise', 0xFF22C55E, Icons.fitness_center_outlined.codePoint),
  DefaultCategoryData(
      'Shopping', 0xFFEC4899, Icons.shopping_bag_outlined.codePoint),
  DefaultCategoryData(
      'Finance', 0xFF0EA5E9, Icons.account_balance_wallet_outlined.codePoint),
  DefaultCategoryData('Family', 0xFFF97316, Icons.family_restroom.codePoint),
];
