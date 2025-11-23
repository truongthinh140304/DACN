import 'package:flutter/foundation.dart';
import '../repositories/schedule_repository.dart';
import '../models/schedule.dart';

class ScheduleViewModel extends ChangeNotifier {
  final ScheduleRepository _scheduleRepository = ScheduleRepository();

  List<Schedule> _schedules = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Schedule> get schedules => _schedules;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Schedule> getTodaySchedules() {
    final today = DateTime.now().toIso8601String().split('T')[0];
    return _schedules.where((s) => s.date == today).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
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
      _errorMessage = 'Error loading schedules: ${e.toString()}';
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
      );
      if (schedule != null) {
        _schedules.add(schedule);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Failed to create schedule';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error creating schedule: ${e.toString()}';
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

