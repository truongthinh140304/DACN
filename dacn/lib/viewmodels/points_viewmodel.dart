import 'package:flutter/foundation.dart';
import '../repositories/points_repository.dart';
import '../models/points_history.dart';
import '../core/utils/error_handler.dart';

class PointsViewModel extends ChangeNotifier {
  final PointsRepository _pointsRepository = PointsRepository();

  List<PointsHistory> _history = [];
  int _totalPoints = 0;
  bool _isLoading = false;
  String? _errorMessage;

  List<PointsHistory> get history => _history;
  int get totalPoints => _totalPoints;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadPoints(int childId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _pointsRepository.getPointsByChild(childId);
      if (result['success']) {
        _history = result['history'] as List<PointsHistory>;
        _totalPoints = result['totalPoints'] as int;
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = ErrorHandler.getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addPoints({
    required int childId,
    required int points,
    String? note,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _pointsRepository.addPoints(
        childId: childId,
        points: points,
        note: note,
      );
      if (success) {
        await loadPoints(childId);
      } else {
        _errorMessage = 'Failed to add points';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      return success;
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

