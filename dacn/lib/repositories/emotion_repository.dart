import '../core/constants/api_constants.dart';
import '../core/services/api_service.dart';
import '../models/emotion.dart';

class EmotionRepository {
  final ApiService _apiService = ApiService();

  Future<List<Emotion>> getEmotionsByChild(int childId) async {
    try {
      final response = await _apiService.get(
        ApiConstants.getEmotionsByChild(childId),
      );

      if (response.statusCode == 200 && response.data['success']) {
        final List<dynamic> data = response.data['data'];
        return data.map((json) => Emotion.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching emotions: $e');
      return [];
    }
  }

  Future<Emotion?> createEmotion({
    required int childId,
    required String mood,
    String? note,
    String? date,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.createEmotion,
        data: {
          'child_id': childId,
          'mood': mood,
          'note': note,
          'date': date,
        },
      );

      if (response.statusCode == 201 && response.data['success']) {
        return Emotion.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      print('Error creating emotion: $e');
      return null;
    }
  }
}

