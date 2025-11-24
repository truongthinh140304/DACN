import 'package:flutter/foundation.dart';
import '../repositories/emotion_repository.dart';
import '../models/emotion.dart';
import '../core/utils/error_handler.dart';
import '../core/utils/date_utils.dart';

class EmotionViewModel extends ChangeNotifier {
  final EmotionRepository _emotionRepository = EmotionRepository();

  List<Emotion> _emotions = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Emotion> get emotions => _emotions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Emotion? getTodayEmotion() {
    final today = DateTime.now();
    try {
      return _emotions.firstWhere((e) => DateUtilsHelper.isSameDay(e.date, today));
    } catch (e) {
      return null;
    }
  }

  Future<void> loadEmotions(int childId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _emotions = await _emotionRepository.getEmotionsByChild(childId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = ErrorHandler.getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createEmotion({
    required int childId,
    required String mood,
    String? note,
    String? date,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final emotion = await _emotionRepository.createEmotion(
        childId: childId,
        mood: mood,
        note: note,
        date: date,
      );
      if (emotion != null) {
        _emotions.add(emotion);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Failed to create emotion';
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

