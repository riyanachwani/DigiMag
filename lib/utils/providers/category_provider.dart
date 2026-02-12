import 'dart:developer';

import 'package:flutter/foundation.dart';

import 'package:digimag/utils/services/user_services.dart';

/// The sections the reader follows. Changes are saved to Firestore straight
/// away and rolled back if the save fails.
class CategoryProvider extends ChangeNotifier {
  CategoryProvider({UserDataSource? service, bool autoLoad = true})
      : _service = service ?? UserService() {
    if (autoLoad) load();
  }

  final UserDataSource _service;
  Set<String> _likedCategories = {};
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;

  Set<String> get likedCategories => Set.unmodifiable(_likedCategories);
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  /// Section ids are lowercase in the API. Older versions saved them
  /// capitalised ("World"), so normalise on the way in.
  static String normalize(String id) => id.trim().toLowerCase();

  bool isLiked(String id) => _likedCategories.contains(normalize(id));

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final stored = await _service.getFavoriteCategories();
      _likedCategories =
          stored.map(normalize).where((id) => id.isNotEmpty).toSet();
      _hasLoaded = true;
    } catch (e) {
      log('Could not load favourite sections: $e');
      _error = 'Could not load your sections.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Follows or unfollows [id]. Returns false when the save failed.
  Future<bool> toggleCategory(String id) async {
    final key = normalize(id);
    if (key.isEmpty) return false;
    final previous = Set<String>.of(_likedCategories);
    if (!_likedCategories.remove(key)) _likedCategories.add(key);
    _error = null;
    notifyListeners();
    try {
      await _service.updateFavoriteCategories(_likedCategories);
      return true;
    } catch (e) {
      log('Could not save favourite sections: $e');
      _likedCategories = previous;
      _error = 'Could not save your change. Please try again.';
      notifyListeners();
      return false;
    }
  }

  /// Kept for older call sites.
  Future<bool> toggleLikeCategory(String id) => toggleCategory(id);

  /// Forgets the current reader's sections, for sign-out.
  void clear() {
    _likedCategories = {};
    _hasLoaded = false;
    _error = null;
    notifyListeners();
  }
}
