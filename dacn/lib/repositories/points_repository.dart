import '../core/constants/api_constants.dart';
import '../core/services/api_service.dart';
import '../models/points_history.dart';

class PointsRepository {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getPointsByChild(int childId) async {
    try {
      final response = await _apiService.get(
        ApiConstants.getPointsByChild(childId),
      );

      if (response.statusCode == 200 && response.data['success']) {
        final data = response.data['data'];
        final List<dynamic> historyData = data['history'];
        final history = historyData
            .map((json) => PointsHistory.fromJson(json))
            .toList();
        final totalPoints = data['totalPoints'] as int;

        return {
          'success': true,
          'history': history,
          'totalPoints': totalPoints,
        };
      }
      return {
        'success': false,
        'history': <PointsHistory>[],
        'totalPoints': 0,
      };
    } catch (e) {
      print('Error fetching points: $e');
      return {
        'success': false,
        'history': <PointsHistory>[],
        'totalPoints': 0,
      };
    }
  }

  Future<bool> addPoints({
    required int childId,
    required int points,
    String? note,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.addPoints,
        data: {
          'child_id': childId,
          'points': points,
          'note': note,
        },
      );

      return response.statusCode == 201 && response.data['success'];
    } catch (e) {
      print('Error adding points: $e');
      return false;
    }
  }
}

