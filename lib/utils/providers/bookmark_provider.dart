import 'dart:developer';

import 'package:flutter/foundation.dart';

import 'package:digimag/models/article.dart';
import 'package:digimag/utils/services/user_services.dart';

/// The reader's saved stories. The home feed, search, article page and
/// bookmarks page all read from here, so a bookmark icon is always in sync.
class BookmarkProvider extends ChangeNotifier {
  BookmarkProvider({UserDataSource? service})
      : _service = service ?? UserService();

  final UserDataSource _service;
  List<SavedBookmark> _saved = [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  final Set<String> _pending = {};

  List<Article> get bookmarks =>
      List.unmodifiable(_saved.map((saved) => saved.article));
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  SavedBookmark? _find(Article article) {
    for (final saved in _saved) {
      if (saved.docId == article.bookmarkKey) return saved;
      // Bookmarks saved by older versions used random document ids,
      // so also match on the story's link.
      if (article.url.isNotEmpty && saved.article.url == article.url) {
        return saved;
      }
    }
    return null;
  }

  bool isBookmarked(Article article) => _find(article) != null;

  Future<void> loadBookmarks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _saved = await _service.getBookmarks();
      _hasLoaded = true;
    } catch (e) {
      log('Could not load bookmarks: $e');
      _error = 'Could not load your bookmarks.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Saves or removes [article]. Returns the new saved state, or null when
  /// the change could not be saved (the list is then left as it was).
  Future<bool?> toggleBookmark(Article article) async {
    final key = article.bookmarkKey;
    if (_pending.contains(key)) return null;
    _pending.add(key);
    final existing = _find(article);
    final previous = List<SavedBookmark>.of(_saved);
    _error = null;
    try {
      if (existing != null) {
        _saved = _saved.where((s) => s.docId != existing.docId).toList();
        notifyListeners();
        await _service.removeBookmark(existing.docId);
        return false;
      } else {
        _saved = [SavedBookmark(key, article), ..._saved];
        notifyListeners();
        await _service.addBookmark(article);
        return true;
      }
    } catch (e) {
      log('Could not update bookmark: $e');
      _saved = previous;
      _error = 'Could not update your bookmarks. Please try again.';
      notifyListeners();
      return null;
    } finally {
      _pending.remove(key);
    }
  }

  Future<void> removeBookmark(Article article) async {
    if (isBookmarked(article)) await toggleBookmark(article);
  }

  /// Forgets the current reader's bookmarks, for sign-out.
  void clear() {
    _saved = [];
    _hasLoaded = false;
    _error = null;
    notifyListeners();
  }
}
