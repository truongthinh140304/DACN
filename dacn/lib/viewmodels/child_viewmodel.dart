import 'package:flutter/foundation.dart';
import '../repositories/child_repository.dart';
import '../models/child.dart';

class ChildViewModel extends ChangeNotifier {
  final ChildRepository _childRepository = ChildRepository();

  List<Child> _children = [];
  Child? _selectedChild;
  bool _isLoading = false;
  String? _errorMessage;

  List<Child> get children => _children;
  Child? get selectedChild => _selectedChild;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadChildren(int parentId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _children = await _childRepository.getChildrenByParent(parentId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading children: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createChild(String name, int age) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final child = await _childRepository.createChild(name, age);
      if (child != null) {
        _children.add(child);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Failed to create child';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error creating child: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadChildDetail(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedChild = await _childRepository.getChildDetail(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading child detail: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectChild(Child child) {
    _selectedChild = child;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

