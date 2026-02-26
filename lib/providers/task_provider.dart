import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/task_model.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  bool _initialized = false;

  List<Task> get tasks => _tasks;

  List<Task> getTasksByCategory(String categoryId) {
    return _tasks.where((task) => task.categoryId == categoryId).toList();
  }

  Future<void> init() async {
    if (_initialized) return;
    await _loadTasks();
    if (_tasks.isEmpty) {
      _addInitialDummyData();
    }
    _initialized = true;
  }

  void _addInitialDummyData() {
    _tasks = [];
    _saveTasks();
  }

  Future<void> addTask(
    String title,
    String categoryId,
    String dateGroup,
  ) async {
    final newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      categoryId: categoryId,
      dateGroup: dateGroup,
    );
    _tasks.add(newTask);
    notifyListeners();
    await _saveTasks();
  }

  Future<void> toggleTaskStatus(String taskId) async {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      _tasks[index] = Task(
        id: _tasks[index].id,
        title: _tasks[index].title,
        categoryId: _tasks[index].categoryId,
        isDone: !_tasks[index].isDone,
        dateGroup: _tasks[index].dateGroup,
      );
      notifyListeners();
      await _saveTasks();
    }
  }

  Future<void> _loadTasks() async {
    final box = await Hive.openBox('tasks_box');
    final tasksData = box.get('tasks_list');
    if (tasksData != null) {
      final List<dynamic> decodedData = json.decode(tasksData);
      _tasks = decodedData.map((item) => Task.fromJson(item)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveTasks() async {
    final box = await Hive.openBox('tasks_box');
    final tasksData = json.encode(_tasks.map((task) => task.toJson()).toList());
    await box.put('tasks_list', tasksData);
  }
}
