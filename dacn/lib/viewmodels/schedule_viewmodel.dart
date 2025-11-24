import 'package:flutter/foundation.dart';
import '../repositories/schedule_repository.dart';
import '../models/schedule.dart';
import '../core/utils/error_handler.dart';
import '../core/utils/date_utils.dart';

class ScheduleViewModel extends ChangeNotifier {
  final ScheduleRepository _scheduleRepository = ScheduleRepository();

  List<Schedule> _schedules = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Schedule> get schedules => _schedules;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Schedule> getTodaySchedules() {
    final today = DateTime.now();
    return _schedules
        .where((s) => DateUtilsHelper.isSameDay(s.date, today))
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  List<Schedule> getUpcomingSchedules({int limit = 10}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final upcoming = _schedules.where((schedule) {
      final scheduleDateTime = _getScheduleDateTime(schedule);
      return scheduleDateTime != null && !scheduleDateTime.isBefore(today);
    }).toList()
      ..sort((a, b) {
        final aDateTime = _getScheduleDateTime(a);
        final bDateTime = _getScheduleDateTime(b);
        if (aDateTime == null || bDateTime == null) return 0;
        return aDateTime.compareTo(bDateTime);
      });

    if (limit <= 0 || upcoming.length <= limit) {
      return upcoming;
    }
    return upcoming.take(limit).toList();
  }

  DateTime? _getScheduleDateTime(Schedule schedule) {
    try {
      final date = DateTime.parse(schedule.date).toLocal();
      final parts = schedule.startTime.split(':');
      final hour = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 0 : 0;
      final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
      final second = parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0;
      return DateTime(date.year, date.month, date.day, hour, minute, second);
    } catch (_) {
      return null;
    }
  }

  Future<void> loadSchedules(int childId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _schedules = await _scheduleRepository.getSchedulesByChild(childId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = ErrorHandler.getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createSchedule({
    required int childId,
    required String type,
    required String startTime,
    required String endTime,
    String? date,
    bool autoCreateTask = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final schedule = await _scheduleRepository.createSchedule(
        childId: childId,
        type: type,
        startTime: startTime,
        endTime: endTime,
        date: date,
        autoCreateTask: autoCreateTask,
      );

      if (schedule != null) {
        // Refresh from server to keep the list in sync across screens/devices.
        await loadSchedules(childId);
        return true;
      } else {
        _errorMessage = 'Failed to create schedule';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorHandler.getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

