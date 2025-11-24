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
    String? colorHex,
  }) async {
    try {
      final data = {
        'child_id': childId,
        'title': title,
        'description': description,
        'reward': reward,
      };
      
      // Thêm color_hex nếu có
      if (colorHex != null && colorHex.isNotEmpty) {
        data['color_hex'] = colorHex;
      }
      
      final response = await _apiService.post(
        ApiConstants.createTask,
        data: data,
      );

      if (response.statusCode == 201 && response.data['success']) {
        final taskData = response.data['data'] as Map<String, dynamic>;
        // Nếu backend không trả về color_hex, thêm vào từ request
        if (colorHex != null && !taskData.containsKey('color_hex')) {
          taskData['color_hex'] = colorHex;
        }
        return Task.fromJson(taskData);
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

