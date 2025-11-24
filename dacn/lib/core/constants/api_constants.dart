import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiConstants {
  // Base URL configuration
  // IMPORTANT: For physical device, you MUST set your computer's IP address
  // 
  // How to find your IP:
  // Windows: ipconfig (look for IPv4 Address)
  // Mac/Linux: ifconfig (look for inet)
  // 
  // Then update the IP below or use setCustomBaseUrl() method
  static const String _defaultPhysicalDeviceIp = '192.168.1.22'; // CHANGE THIS TO YOUR IP!
  
  static const String _port = '3000';
  static const String _apiPath = '/api';
  
  // Auto-detect base URL based on platform
  // NOTE: This is synchronous, so it uses default IP
  // For custom IP, use getBaseUrl() async method instead
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:$_port$_apiPath';
    } else if (Platform.isAndroid) {
      // Default to physical device IP (user should update _defaultPhysicalDeviceIp)
      return 'http://$_defaultPhysicalDeviceIp:$_port$_apiPath';
    } else if (Platform.isIOS) {
      return 'http://$_defaultPhysicalDeviceIp:$_port$_apiPath';
    } else {
      return 'http://localhost:$_port$_apiPath';
    }
  }
  
  // Async method to get base URL (checks for custom URL first)
  static Future<String> getBaseUrl() async {
    // Check for custom URL first
    final customUrl = await getCustomBaseUrl();
    if (customUrl != null && customUrl.isNotEmpty) {
      return customUrl;
    }
    
    // Otherwise use default based on platform
    return baseUrl;
  }
  
  // Method to set custom base URL (for physical device)
  static Future<void> setCustomBaseUrl(String ipAddress) async {
    final prefs = await SharedPreferences.getInstance();
    final customUrl = 'http://$ipAddress:$_port$_apiPath';
    await prefs.setString('custom_base_url', customUrl);
  }
  
  // Method to get custom base URL if set
  static Future<String?> getCustomBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('custom_base_url');
  }
  
  // Method to clear custom base URL
  static Future<void> clearCustomBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('custom_base_url');
  }

  // Auth endpoints
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String getMe = '/auth/me';

  // Parent endpoints
  static String getParent(int id) => '/parents/$id';
  static String updateParent(int id) => '/parents/$id';

  // Children endpoints
  static const String createChild = '/children';
  static String getChildrenByParent(int parentId) => '/children/$parentId';
  static String getChildDetail(int id) => '/children/detail/$id';
  static String updateChildAvatar(int id) => '/children/$id/avatar';
  static String deleteChild(int id) => '/children/$id';

  // Schedule endpoints
  static const String createSchedule = '/schedules';
  static String getSchedulesByChild(int childId) => '/schedules/$childId';

  // Task endpoints
  static const String createTask = '/tasks';
  static String getTasksByChild(int childId) => '/tasks/$childId';
  static String completeTask(int taskId) => '/tasks/$taskId/complete';

  // Points endpoints
  static const String addPoints = '/points';
  static String getPointsByChild(int childId) => '/points/$childId';

  // Emotion endpoints
  static const String createEmotion = '/emotions';
  static String getEmotionsByChild(int childId) => '/emotions/$childId';
}

