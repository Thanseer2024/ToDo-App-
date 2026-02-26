import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/category_model.dart';

class CategoryProvider with ChangeNotifier {
  List<Category> _categories = [];
  bool _initialized = false;

  List<Category> get categories => [..._categories];

  Future<void> init() async {
    if (_initialized) return;
    await _loadCategories();
    _initialized = true;
  }

  Future<void> _loadCategories() async {
    final box = await Hive.openBox('categories_box');
    final data = box.get('categories_list');

    if (data != null) {
      final List<dynamic> decoded = json.decode(data);
      _categories = decoded.map((item) => Category.fromJson(item)).toList();
    } else {
      // Start with empty list so users can create their own
      _categories = [];
      await _saveCategories();
    }
    notifyListeners();
  }

  Future<void> _saveCategories() async {
    final box = await Hive.openBox('categories_box');
    final data = json.encode(_categories.map((c) => c.toJson()).toList());
    await box.put('categories_list', data);
  }

  String addCategory(String title, String emoji) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final newCategory = Category(
      id: id,
      title: title,
      emoji: emoji,
      taskCount: 0,
    );
    _categories.add(newCategory);
    _saveCategories();
    notifyListeners();
    return id;
  }
}
