import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';

class TaskListScreen extends StatefulWidget {
  final Category category;

  const TaskListScreen({super.key, required this.category});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      if (mounted) {
        context.read<TaskProvider>().init();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>().getTasksByCategory(
      widget.category.id,
    );

    // Group tasks by dateGroup
    Map<String, List<Task>> groupedTasks = {};
    for (var task in tasks) {
      if (!groupedTasks.containsKey(task.dateGroup)) {
        groupedTasks[task.dateGroup] = [];
      }
      groupedTasks[task.dateGroup]!.add(task);
    }

    // Sort order for date headers according to design: Today, Tomorrow, others
    final sortedGroups = groupedTasks.keys.toList();
    sortedGroups.sort((a, b) {
      if (a == 'Today') return -1;
      if (b == 'Today') return 1;
      if (a == 'Tomorrow') return -1;
      if (b == 'Tomorrow') return 1;
      return a.compareTo(b);
    });

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(widget.category.title),
        centerTitle: true,
        actions: [IconButton(icon: const Icon(Icons.search), onPressed: () {})],
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        itemCount: sortedGroups.length,
        itemBuilder: (context, groupIndex) {
          final groupTitle = sortedGroups[groupIndex];
          final groupTasks = groupedTasks[groupTitle]!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Text(
                  groupTitle,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              ...groupTasks
                  .map((task) => _buildTaskItem(context, task))
                  .toList(),
            ],
          );
        },
      ),
      floatingActionButton: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? const Color(0xFF2D3E50)
              : Colors.white,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: IconButton(
          icon: Icon(
            Icons.add,
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.white
                : const Color(0xFF5C79BB),
            size: 32,
          ),
          onPressed: () => _showAddTaskDialog(context),
        ),
      ),
    );
  }

  Widget _buildTaskItem(BuildContext context, Task task) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: GestureDetector(
        onTap: () => context.read<TaskProvider>().toggleTaskStatus(task.id),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: task.isDone
                    ? null
                    : Border.all(
                        color: Colors.green.withOpacity(0.5),
                        width: 1.5,
                        style: BorderStyle.solid,
                      ),
                color: task.isDone ? Colors.green : Colors.transparent,
              ),
              child: task.isDone
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                task.title,
                style: TextStyle(
                  fontSize: 16,
                  decoration: task.isDone ? TextDecoration.lineThrough : null,
                  color: task.isDone
                      ? Colors.grey
                      : Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final controller = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF384657) : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: isDark
                    ? null
                    : Border.all(color: Colors.black12, width: 1),
              ),
              child: TextField(
                controller: controller,
                autofocus: true,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  hintText: 'Type your task...',
                  hintStyle: TextStyle(
                    color: isDark ? Colors.grey : Colors.grey[600],
                  ),
                  border: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                ),
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    context.read<TaskProvider>().addTask(
                      value,
                      widget.category.id,
                      'Today',
                    );
                    Navigator.pop(context);
                  }
                },
              ),
            ),
            Positioned(
              right: -10,
              top: -15,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white : const Color(0xFF2D3E50),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close,
                    color: isDark ? const Color(0xFF5C79BB) : Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
