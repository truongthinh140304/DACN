import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;
  String? _token;

  Future<void> init() async {
    // Get base URL (check for custom URL first)
    final baseUrl = await ApiConstants.getBaseUrl();
    
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Load token from storage
    _loadToken();

    // Add interceptor to attach token
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          // Token expired or invalid
          _token = null;
          _saveToken(null);
        }
        return handler.next(error);
      },
    ));
  }

  Future<void> _loadToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('auth_token');
      if (_token != null) {
        _dio.options.headers['Authorization'] = 'Bearer $_token';
      }
    } catch (e) {
      print('Error loading token: $e');
    }
  }

  Future<void> _saveToken(String? token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (token != null) {
        await prefs.setString('auth_token', token);
        _token = token;
        _dio.options.headers['Authorization'] = 'Bearer $_token';
      } else {
        await prefs.remove('auth_token');
        _token = null;
        _dio.options.headers.remove('Authorization');
      }
    } catch (e) {
      print('Error saving token: $e');
    }
  }

  Future<void> setToken(String token) async {
    await _saveToken(token);
  }

  Future<void> clearToken() async {
    await _saveToken(null);
  }

  String? getToken() => _token;
  
  // Method to update base URL (useful when user changes IP)
  Future<void> updateBaseUrl(String newBaseUrl) async {
    _dio.options.baseUrl = newBaseUrl;
  }

  // Generic GET request
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await _dio.get(path, queryParameters: queryParameters);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Generic POST request
  Future<Response> post(String path, {dynamic data}) async {
    try {
      final response = await _dio.post(path, data: data);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Generic PUT request
  Future<Response> put(String path, {dynamic data}) async {
    try {
      final response = await _dio.put(path, data: data);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Generic DELETE request
  Future<Response> delete(String path) async {
    try {
      final response = await _dio.delete(path);
      return response;
    } catch (e) {
      rethrow;
    }
  }
}

