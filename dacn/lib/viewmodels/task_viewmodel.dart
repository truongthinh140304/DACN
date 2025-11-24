import 'package:flutter/foundation.dart';
import '../repositories/task_repository.dart';
import '../models/task.dart';
import '../core/utils/error_handler.dart';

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
      _errorMessage = ErrorHandler.getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createTask({
    required int childId,
    required String title,
    String? description,
    int reward = 0,
    String? colorHex,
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
        colorHex: colorHex,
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
      _errorMessage = ErrorHandler.getErrorMessage(e);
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
      // Lấy childId từ task trước khi complete
      final task = _tasks.firstWhere((t) => t.id == taskId, orElse: () => _tasks.first);
      final childId = task.childId;
      
      final success = await _taskRepository.completeTask(taskId, password);
      if (success) {
        // Reload tasks từ server để đảm bảo dữ liệu được đồng bộ
        await loadTasks(childId);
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
      _errorMessage = ErrorHandler.getErrorMessage(e);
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

