import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../data/task_service.dart';
import '../models/task_model.dart';

class TaskProvider extends ChangeNotifier {
  TaskProvider({required TaskService taskService}) : _taskService = taskService;

  final TaskService _taskService;

  List<TaskModel> tasks = [];
  bool isLoading = false;
  String? errorMessage;
  bool isUnauthorized = false;

  Future<bool> fetchTasks() async {
    return _run(() async {
      tasks = await _taskService.getTasks();
    });
  }

  Future<bool> createTask(TaskModel task) async {
    return _run(() async {
      final createdTask = await _taskService.createTask(task);
      tasks = [createdTask, ...tasks];
    });
  }

  Future<bool> updateTask(String id, TaskModel task) async {
    return _run(() async {
      final updatedTask = await _taskService.updateTask(id, task);
      tasks = tasks.map((item) => item.id == id ? updatedTask : item).toList();
    });
  }

  Future<bool> deleteTask(String id) async {
    return _run(() async {
      await _taskService.deleteTask(id);
      tasks = tasks.where((task) => task.id != id).toList();
    });
  }

  Future<bool> _run(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    isUnauthorized = false;
    notifyListeners();

    try {
      await action();
      return true;
    } catch (error) {
      errorMessage = _messageFrom(error);
      isUnauthorized = error is UnauthorizedException;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _messageFrom(Object error) {
    if (error is AppException) return error.message;
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}
