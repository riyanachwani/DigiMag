import 'package:digimag/models/article.dart';
import 'package:digimag/utils/services/user_services.dart';

/// In-memory stand-in for Firestore used by provider tests.
class FakeUserData implements UserDataSource {
  Set<String> favorites;
  final Map<String, Article> bookmarks;
  bool failWrites = false;
  bool failReads = false;
  int writes = 0;

  FakeUserData({Set<String>? favorites, Map<String, Article>? bookmarks})
      : favorites = favorites ?? {},
        bookmarks = bookmarks ?? {};

  void _checkRead() {
    if (failReads) throw Exception('read failed');
  }

  void _checkWrite() {
    writes++;
    if (failWrites) throw Exception('write failed');
  }

  @override
  Future<Map<String, String?>> getUserInfo() async {
    _checkRead();
    return {'Name': 'Riya', 'Email': 'reader@example.com'};
  }

  @override
  Future<Set<String>> getFavoriteCategories() async {
    _checkRead();
    return Set.of(favorites);
  }

  @override
  Future<void> updateFavoriteCategories(Set<String> value) async {
    _checkWrite();
    favorites = Set.of(value);
  }

  @override
  Future<List<SavedBookmark>> getBookmarks() async {
    _checkRead();
    return bookmarks.entries.map((e) => SavedBookmark(e.key, e.value)).toList();
  }

  @override
  Future<String> addBookmark(Article article) async {
    _checkWrite();
    bookmarks[article.bookmarkKey] = article;
    return article.bookmarkKey;
  }

  @override
  Future<void> removeBookmark(String docId) async {
    _checkWrite();
    bookmarks.remove(docId);
  }
}
