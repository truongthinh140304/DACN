class ApiConstants {
  // Base URL - Change this to your backend URL
  static const String baseUrl = 'http://localhost:3000/api';
  // For Android emulator, use: http://10.0.2.2:3000/api
  // For iOS simulator, use: http://localhost:3000/api
  // For physical device, use your computer's IP: http://192.168.1.x:3000/api

  // Auth endpoints
  static const String register = '/auth/register';
  static const String login = '/auth/login';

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

