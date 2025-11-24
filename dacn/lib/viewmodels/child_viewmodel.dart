import 'package:flutter/foundation.dart';
import '../repositories/child_repository.dart';
import '../models/child.dart';
import '../core/utils/error_handler.dart';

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
      _errorMessage = ErrorHandler.getErrorMessage(e);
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
      _errorMessage = ErrorHandler.getErrorMessage(e);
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
      _errorMessage = ErrorHandler.getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectChild(Child child) {
    _selectedChild = child;
    notifyListeners();
  }

  Future<bool> updateChildAvatar(int id, String? avatarUrl, int parentId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _childRepository.updateChildAvatar(id, avatarUrl);
      if (success) {
        // Update the child in the list immediately with the new avatar
        final index = _children.indexWhere((child) => child.id == id);
        if (index != -1) {
          final updatedChild = Child(
            id: _children[index].id,
            parentId: _children[index].parentId,
            name: _children[index].name,
            age: _children[index].age,
            avatarUrl: avatarUrl, // Keep the local value we just set
            createdAt: _children[index].createdAt,
            totalPoints: _children[index].totalPoints,
          );
          _children[index] = updatedChild;
        }
        // Also update selected child if it's the same
        if (_selectedChild?.id == id) {
          _selectedChild = Child(
            id: _selectedChild!.id,
            parentId: _selectedChild!.parentId,
            name: _selectedChild!.name,
            age: _selectedChild!.age,
            avatarUrl: avatarUrl, // Keep the local value we just set
            createdAt: _selectedChild!.createdAt,
            totalPoints: _selectedChild!.totalPoints,
          );
        }
        _isLoading = false;
        notifyListeners(); // Notify immediately with updated data
        
        // Reload children in background to sync with server, but preserve data URL if we just set it
        loadChildren(parentId).then((_) {
          // After reload, preserve the data URL we just set if:
          // 1. Server returned null/empty, OR
          // 2. Server returned a non-data URL (we prefer our data URL)
          final index = _children.indexWhere((child) => child.id == id);
          if (index != -1 && avatarUrl != null && avatarUrl.startsWith('data:')) {
            final serverAvatarUrl = _children[index].avatarUrl;
            // If server returned null/empty or non-data URL, keep our data URL
            if (serverAvatarUrl == null || 
                serverAvatarUrl.isEmpty || 
                !serverAvatarUrl.startsWith('data:')) {
              final mergedChild = Child(
                id: _children[index].id,
                parentId: _children[index].parentId,
                name: _children[index].name,
                age: _children[index].age,
                avatarUrl: avatarUrl, // Preserve our data URL
                createdAt: _children[index].createdAt,
                totalPoints: _children[index].totalPoints,
              );
              _children[index] = mergedChild;
              notifyListeners();
            }
          }
        }).catchError((e) {
          print('Error reloading children: $e');
        });
        
        return true;
      } else {
        _errorMessage = 'Failed to update avatar';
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

  Future<bool> deleteChild(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _childRepository.deleteChild(id);
      if (success) {
        _children.removeWhere((child) => child.id == id);
        if (_selectedChild?.id == id) {
          _selectedChild = null;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Failed to delete child';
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

