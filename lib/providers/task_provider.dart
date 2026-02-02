import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/database_service.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  final DatabaseService _dbService = DatabaseService();

  List<Task> get tasks => _tasks;

  // Loading state
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();
    try {
      _tasks = await _dbService.getTasks();
    } catch (e) {
      if (kDebugMode) print("Error loading tasks: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask(Task task) async {
    await _dbService.insertTask(task);
    _tasks.add(task);
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await _dbService.updateTask(task);
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    await _dbService.deleteTask(id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  // Toggle Main Task
  Future<void> toggleTaskCompletion(Task task) async {
    // 1. Toggle state
    final isNowCompleted = !task.isCompleted;
    final updatedTask = task.copyWith(isCompleted: isNowCompleted);
    await updateTask(updatedTask);

    // 2. If completed, schedule auto-delete
    if (isNowCompleted) {
      Future.delayed(const Duration(seconds: 2), () async {
        // Check if the task is still in our list and still completed
        final index = _tasks.indexWhere((t) => t.id == task.id);
        if (index != -1) {
          final currentTask = _tasks[index];
          // Determine if user has reverted the change in the meantime
          if (currentTask.isCompleted) {
            await deleteTask(task.id);
            if (kDebugMode) print("Auto-deleted task: ${task.title}");
          }
        }
      });
    }
  }

  // Toggle SubTask
  Future<void> toggleSubTaskCompletion(Task task, SubTask subTask) async {
    final subTasks = List<SubTask>.from(task.subTasks);
    final index = subTasks.indexWhere((s) => s.id == subTask.id);
    if (index != -1) {
      subTasks[index] = SubTask(
        id: subTask.id,
        parentId: subTask.parentId,
        title: subTask.title,
        deadline: subTask.deadline,
        isCompleted: !subTask.isCompleted,
      );
      final updatedTask = task.copyWith(subTasks: subTasks);
      await updateTask(updatedTask);
    }
  }

  // Salami Helper: Calculate progress
  double getTaskProgress(Task task) {
    if (task.subTasks.isEmpty) return task.isCompleted ? 1.0 : 0.0;
    final completed = task.subTasks.where((s) => s.isCompleted).length;
    return completed / task.subTasks.length;
  }
}
