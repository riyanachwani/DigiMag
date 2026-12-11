import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🟢 Utility method to get the current user
  Future<User?> _getCurrentUser() async {
    User? user = _auth.currentUser;
    if (user == null) log('❌ No user logged in');
    return user;
  }

  // 🟢 Get user info
  Future<Map<String, String?>> getUserInfo() async {
    User? user = await _getCurrentUser();
    if (user == null) throw Exception('❌ No user logged in');

    DocumentSnapshot userDoc =
        await _firestore.collection('users').doc(user.uid).get();
    if (!userDoc.exists) throw Exception('❌ User document does not exist');

    String? name =
        (userDoc.data() as Map<String, dynamic>?)?['Name'] ?? 'Unknown User';
    String? email = user.email ?? 'No Email';

    return {'Name': name, 'Email': email};
  }

  Future<Set<String>> getFavoriteCategories() async {
    User? user = await _getCurrentUser();
    if (user == null) return {}; // 🛠 Return empty set if no user

    DocumentReference userDocRef = _firestore.collection('users').doc(user.uid);
    DocumentSnapshot userDoc = await userDocRef.get();

    if (!userDoc.exists) {
      await userDocRef.set({'Favorites': []},
          SetOptions(merge: true)); // 🛠 Initialize if not exists
      log("❌ No existing document. Initialized with empty Favorites.");
      return {};
    }

    var data = userDoc.data() as Map<String, dynamic>?;

    // Log the fetched data
    log("✅ Fetched user data: $data");

    List<dynamic>? favorites = data?['Favorites'] as List<dynamic>?;

    if (favorites == null) {
      log("❌ Favorites field is empty or null.");
    } else {
      log("✅ Fetched favorite categories: $favorites");
    }

    return Set<String>.from(favorites ?? []);
  }

  // 🟢 Update favorite categories
  Future<void> updateFavoriteCategories(Set<String> favorites) async {
    User? user = await _getCurrentUser();
    if (user == null) throw Exception('❌ No user logged in');

    DocumentReference userDocRef = _firestore.collection('users').doc(user.uid);
    await userDocRef
        .set({'Favorites': favorites.toList()}, SetOptions(merge: true));
    log("✅ Updated favorite categories: ${favorites.toList()}");
  }

  Future<void> addFavoriteCategory(String category) async {
    User? user = await _getCurrentUser();
    if (user != null) {
      DocumentReference userDocRef =
          _firestore.collection('users').doc(user.uid);
      try {
        DocumentSnapshot userDoc = await userDocRef.get();

        if (!userDoc.exists) {
          // If document doesn't exist, create it with an empty Favorites array
          await userDocRef.set({'Favorites': []});
          log("✅ User document created with empty Favorites.");
        }

        // Add the category to the Favorites array
        await userDocRef.update({
          'Favorites': FieldValue.arrayUnion([category])
        });

        log("✅ Added category: $category to favorites.");
      } catch (e) {
        log("❌ Failed to add category to favorites: $e");
      }
    } else {
      log("❌ No user logged in. Cannot add favorite category.");
    }
  }

  // 🟢 Remove a favorite category
  Future<void> removeFavoriteCategory(String category) async {
    User? user = await _getCurrentUser();
    if (user != null) {
      DocumentReference userDocRef =
          _firestore.collection('users').doc(user.uid);
      try {
        await userDocRef.update({
          'Favorites': FieldValue.arrayRemove([category])
        });
        log("✅ Removed favorite category: $category");
      } catch (e) {
        log("❌ Failed to remove favorite category: $e");
      }
    } else {
      log("❌ No user logged in. Cannot remove favorite category.");
    }
  }

  // 🟢 Check if an article is bookmarked
  Future<bool> checkIfBookmarked(String articleTitle) async {
    User? user = await _getCurrentUser();
    if (user != null) {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('bookmarks')
          .where('title', isEqualTo: articleTitle)
          .get();
      return snapshot.docs.isNotEmpty;
    }
    return false;
  }

  // 🟢 Save an article to bookmarks
  Future<void> addBookmark(Map<String, dynamic> article) async {
    User? user = await _getCurrentUser();
    if (user != null) {
      try {
        log("🟢 Trying to add bookmark for article: ${article['title']}");
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('bookmarks')
            .add(article);
        log("✅ Bookmark added successfully: ${article['title']}");
      } catch (e) {
        log("❌ Failed to add bookmark: $e");
      }
    } else {
      log("❌ No user logged in. Cannot add bookmark.");
    }
  }

  // 🟢 Remove an article from bookmarks
  Future<void> removeBookmark(String articleId) async {
    User? user = await _getCurrentUser();
    if (user != null) {
      try {
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('bookmarks')
            .doc(articleId)
            .delete();
        log("✅ Bookmark removed successfully.");
      } catch (e) {
        log("❌ Failed to remove bookmark: $e");
      }
    } else {
      log("❌ No user logged in. Cannot remove bookmark.");
    }
  }

  // 🟢 Get all bookmarked articles
  Future<List<Map<String, dynamic>>> getBookmarks() async {
    User? user = await _getCurrentUser();
    if (user != null) {
      try {
        QuerySnapshot snapshot = await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('bookmarks')
            .get();
        return snapshot.docs
            .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
            .toList();
      } catch (e) {
        log("❌ Failed to fetch bookmarks: $e");
        return [];
      }
    }
    return [];
  }
}
