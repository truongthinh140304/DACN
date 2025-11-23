import '../core/constants/api_constants.dart';
import '../core/services/api_service.dart';
import '../models/child.dart';

class ChildRepository {
  final ApiService _apiService = ApiService();

  Future<List<Child>> getChildrenByParent(int parentId) async {
    try {
      final response = await _apiService.get(
        ApiConstants.getChildrenByParent(parentId),
      );

      if (response.statusCode == 200 && response.data['success']) {
        final List<dynamic> data = response.data['data'];
        return data.map((json) => Child.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching children: $e');
      return [];
    }
  }

  Future<Child?> getChildDetail(int id) async {
    try {
      final response = await _apiService.get(
        ApiConstants.getChildDetail(id),
      );

      if (response.statusCode == 200 && response.data['success']) {
        return Child.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      print('Error fetching child detail: $e');
      return null;
    }
  }

  Future<Child?> createChild(String name, int age) async {
    try {
      final response = await _apiService.post(
        ApiConstants.createChild,
        data: {
          'name': name,
          'age': age,
        },
      );

      if (response.statusCode == 201 && response.data['success']) {
        return Child.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      print('Error creating child: $e');
      return null;
    }
  }
}

