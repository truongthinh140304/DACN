import 'package:flutter/foundation.dart';
import '../repositories/task_repository.dart';
import '../models/task.dart';

class TaskViewModel extends ChangeNotifier {
  final TaskRepository _taskRepository = TaskRepository();

  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Task> get pendingTasks => _tasks.where((t) => t.status == 'pending').toList();
  List<Task> get completedTasks => _tasks.where((t) => t.isCompleted).toList();

  Future<void> loadTasks(int childId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _taskRepository.getTasksByChild(childId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading tasks: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createTask({
    required int childId,
    required String title,
    String? description,
    int reward = 0,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final task = await _taskRepository.createTask(
        childId: childId,
        title: title,
        description: description,
        reward: reward,
      );
      if (task != null) {
        _tasks.add(task);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Failed to create task';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error creating task: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> completeTask(int taskId, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _taskRepository.completeTask(taskId, password);
      if (success) {
        final index = _tasks.indexWhere((t) => t.id == taskId);
        if (index != -1) {
          _tasks[index] = Task(
            id: _tasks[index].id,
            childId: _tasks[index].childId,
            title: _tasks[index].title,
            description: _tasks[index].description,
            reward: _tasks[index].reward,
            status: 'completed',
            createdAt: _tasks[index].createdAt,
            updatedAt: DateTime.now(),
          );
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Failed to complete task';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error completing task: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

