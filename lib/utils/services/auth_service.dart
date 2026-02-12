import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:digimag/utils/auth_errors.dart';
import 'package:digimag/utils/services/user_services.dart';

/// A sign-in problem with a message that is safe to show the reader.
class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);

  @override
  String toString() => message;
}

/// Email, Google and password-reset flows in one place, so every screen
/// handles errors and the saved session the same way.
class AuthService {
  AuthService({FirebaseAuth? auth, UserService? users})
      : _authOverride = auth,
        _users = users ?? UserService(auth: auth);

  static const _webClientId =
      '1058201854206-2vtgp3rb978b8itl4o92or1vhpqblilf.apps.googleusercontent.com';
  static const loggedInKey = 'isLoggedIn';

  final FirebaseAuth? _authOverride;
  final UserService _users;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  static Future<void> _remember(bool loggedIn) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(loggedInKey, loggedIn);
  }

  Future<User> signIn(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
      await _remember(true);
      return result.user!;
    } on FirebaseAuthException catch (e) {
      log('Sign-in failed: ${e.code}');
      throw AuthFailure(authErrorMessage(e.code));
    }
  }

  Future<User> register(String name, String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      final user = result.user!;
      await user.updateDisplayName(name.trim());
      await _users.saveProfile(user, name: name);
      await _remember(true);
      return user;
    } on FirebaseAuthException catch (e) {
      log('Registration failed: ${e.code}');
      throw AuthFailure(authErrorMessage(e.code));
    }
  }

  /// Returns null when the reader closes the Google account picker.
  Future<User?> signInWithGoogle() async {
    try {
      final googleSignIn = GoogleSignIn(clientId: kIsWeb ? _webClientId : null);
      final account = await googleSignIn.signIn();
      if (account == null) return null;
      final tokens = await account.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: tokens.accessToken,
        idToken: tokens.idToken,
      );
      final result = await _auth.signInWithCredential(credential);
      final user = result.user!;
      // Merge, so signing in again never wipes favourites or bookmarks.
      await _users.saveProfile(user, name: user.displayName);
      await _remember(true);
      return user;
    } on FirebaseAuthException catch (e) {
      log('Google sign-in failed: ${e.code}');
      throw AuthFailure(authErrorMessage(e.code));
    } catch (e) {
      log('Google sign-in failed: $e');
      throw const AuthFailure(
          'Google sign-in did not complete. Please try again.');
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      // Don't reveal whether an account exists for this address.
      if (e.code == 'user-not-found') return;
      throw AuthFailure(authErrorMessage(e.code));
    }
  }

  Future<void> signOut() async {
    try {
      await GoogleSignIn().signOut();
    } catch (_) {
      // Not signed in with Google.
    }
    await _auth.signOut();
    await _remember(false);
  }

  /// True only when the saved flag and Firebase agree that someone is
  /// signed in, so a stale flag can't open the dashboard with no user.
  static Future<bool> hasSession({FirebaseAuth? auth}) async {
    final prefs = await SharedPreferences.getInstance();
    final flag = prefs.getBool(loggedInKey) ?? false;
    final user = (auth ?? FirebaseAuth.instance).currentUser;
    if (flag && user == null) await _remember(false);
    return flag && user != null;
  }
}
