import '../core/constants/api_constants.dart';
import '../core/services/api_service.dart';
import '../models/task.dart';

class TaskRepository {
  final ApiService _apiService = ApiService();

  Future<List<Task>> getTasksByChild(int childId) async {
    try {
      final response = await _apiService.get(
        ApiConstants.getTasksByChild(childId),
      );

      if (response.statusCode == 200 && response.data['success']) {
        final List<dynamic> data = response.data['data'];
        return data.map((json) => Task.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching tasks: $e');
      return [];
    }
  }

  Future<Task?> createTask({
    required int childId,
    required String title,
    String? description,
    int reward = 0,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.createTask,
        data: {
          'child_id': childId,
          'title': title,
          'description': description,
          'reward': reward,
        },
      );

      if (response.statusCode == 201 && response.data['success']) {
        return Task.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      print('Error creating task: $e');
      return null;
    }
  }

  Future<bool> completeTask(int taskId, String password) async {
    try {
      final response = await _apiService.put(
        ApiConstants.completeTask(taskId),
        data: {
          'password': password,
        },
      );

      return response.statusCode == 200 && response.data['success'];
    } catch (e) {
      print('Error completing task: $e');
      return false;
    }
  }
}

