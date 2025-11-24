import '../core/constants/api_constants.dart';
import '../core/services/api_service.dart';
import '../models/schedule.dart';

class ScheduleRepository {
  final ApiService _apiService = ApiService();

  Future<List<Schedule>> getSchedulesByChild(int childId) async {
    try {
      final response = await _apiService.get(
        ApiConstants.getSchedulesByChild(childId),
      );

      if (response.statusCode == 200 && response.data['success']) {
        final List<dynamic> data = response.data['data'];
        return data.map((json) => Schedule.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching schedules: $e');
      return [];
    }
  }

  Future<Schedule?> createSchedule({
    required int childId,
    required String type,
    required String startTime,
    required String endTime,
    String? date,
    bool autoCreateTask = false,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.createSchedule,
        data: {
          'child_id': childId,
          'type': type,
          'start_time': startTime,
          'end_time': endTime,
          'date': date,
          'auto_create_task': autoCreateTask,
        },
      );

      if (response.statusCode == 201 && response.data['success']) {
        return Schedule.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      print('Error creating schedule: $e');
      return null;
    }
  }
}

