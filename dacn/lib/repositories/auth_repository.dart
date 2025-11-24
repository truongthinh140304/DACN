import '../core/constants/api_constants.dart';
import '../core/services/api_service.dart';
import '../core/services/storage_service.dart';
import '../core/utils/error_handler.dart';
import '../models/parent.dart';

class AuthRepository {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    try {
      final response = await _apiService.post(
        ApiConstants.register,
        data: {
          'name': name,
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 201 && response.data['success']) {
        final data = response.data['data'];
        final token = data['token'];
        final parent = Parent.fromJson(data['parent']);

        // Save token and user data
        await _apiService.setToken(token);
        await _storageService.saveUserData(parent.id, parent.name, parent.email);

        return {
          'success': true,
          'parent': parent,
          'token': token,
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Registration failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': ErrorHandler.getErrorMessage(e),
      };
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiService.post(
        ApiConstants.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200 && response.data['success']) {
        final data = response.data['data'];
        final token = data['token'];
        final parent = Parent.fromJson(data['parent']);

        // Save token and user data
        await _apiService.setToken(token);
        await _storageService.saveUserData(parent.id, parent.name, parent.email);

        return {
          'success': true,
          'parent': parent,
          'token': token,
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Login failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': ErrorHandler.getErrorMessage(e),
      };
    }
  }

  Future<void> logout() async {
    await _apiService.clearToken();
    await _storageService.clearAll();
  }

  Future<bool> isLoggedIn() async {
    final token = _apiService.getToken();
    return token != null && token.isNotEmpty;
  }
}

