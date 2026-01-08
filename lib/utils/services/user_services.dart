import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:digimag/models/article.dart';

/// A bookmark as stored in Firestore: the article plus its document id.
class SavedBookmark {
  final String docId;
  final Article article;

  const SavedBookmark(this.docId, this.article);
}

/// Everything the app reads and writes for the signed-in reader.
/// Providers depend on this interface so tests can use an in-memory fake.
abstract class UserDataSource {
  Future<Map<String, String?>> getUserInfo();
  Future<Set<String>> getFavoriteCategories();
  Future<void> updateFavoriteCategories(Set<String> favorites);
  Future<List<SavedBookmark>> getBookmarks();
  Future<String> addBookmark(Article article);
  Future<void> removeBookmark(String docId);
}

/// Thrown when an action needs a signed-in reader and nobody is signed in.
class NotSignedInException implements Exception {
  @override
  String toString() => 'Please sign in again to continue.';
}

/// Firestore-backed implementation. Data lives in `users/{uid}` with a
/// `Favorites` array and a `bookmarks` sub-collection.
class UserService implements UserDataSource {
  UserService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _authOverride = auth,
        _firestoreOverride = firestore;

  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  DocumentReference<Map<String, dynamic>> _userDoc(User user) =>
      _firestore.collection('users').doc(user.uid);

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) throw NotSignedInException();
    return user;
  }

  /// Creates or updates the reader's profile without touching their
  /// favourites or bookmarks.
  Future<void> saveProfile(User user, {String? name}) async {
    await _userDoc(user).set({
      if (name != null && name.trim().isNotEmpty) 'Name': name.trim(),
      'Email': user.email ?? '',
    }, SetOptions(merge: true));
  }

  @override
  Future<Map<String, String?>> getUserInfo() async {
    final user = _requireUser();
    final doc = await _userDoc(user).get();
    final data = doc.data() ?? const <String, dynamic>{};
    final storedName = data['Name']?.toString();
    final name = (storedName != null && storedName.isNotEmpty)
        ? storedName
        : (user.displayName ?? '');
    return {'Name': name, 'Email': user.email};
  }

  @override
  Future<Set<String>> getFavoriteCategories() async {
    final user = _auth.currentUser;
    if (user == null) return {};
    final doc = await _userDoc(user).get();
    final favorites = doc.data()?['Favorites'];
    if (favorites is! List) return {};
    return favorites.map((f) => f.toString()).toSet();
  }

  @override
  Future<void> updateFavoriteCategories(Set<String> favorites) async {
    final user = _requireUser();
    await _userDoc(user)
        .set({'Favorites': favorites.toList()}, SetOptions(merge: true));
  }

  CollectionReference<Map<String, dynamic>> _bookmarks(User user) =>
      _userDoc(user).collection('bookmarks');

  @override
  Future<List<SavedBookmark>> getBookmarks() async {
    final user = _auth.currentUser;
    if (user == null) return [];
    final snapshot = await _bookmarks(user).get();
    final list = snapshot.docs
        .map((doc) => SavedBookmark(doc.id, Article.fromMap(doc.data())))
        .toList();
    log('Loaded ${list.length} bookmarks');
    return list;
  }

  /// Saves under the article's own key, so saving twice cannot duplicate it.
  @override
  Future<String> addBookmark(Article article) async {
    final user = _requireUser();
    final key = article.bookmarkKey;
    await _bookmarks(user).doc(key).set({
      ...article.toMap(),
      'savedAt': FieldValue.serverTimestamp(),
    });
    return key;
  }

  @override
  Future<void> removeBookmark(String docId) async {
    final user = _requireUser();
    await _bookmarks(user).doc(docId).delete();
  }
}
