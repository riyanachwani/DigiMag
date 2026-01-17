/// Turns Firebase Auth error codes into messages readers understand.
String authErrorMessage(String code) {
  switch (code) {
    case 'invalid-email':
      return 'That email address is not valid.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
    case 'INVALID_LOGIN_CREDENTIALS':
      return 'The email or password is incorrect.';
    case 'email-already-in-use':
      return 'An account already exists for this email. Try signing in.';
    case 'weak-password':
      return 'Please choose a stronger password.';
    case 'too-many-requests':
      return 'Too many attempts. Please wait a few minutes and try again.';
    case 'network-request-failed':
      return 'You seem to be offline. Check your connection and try again.';
    case 'account-exists-with-different-credential':
      return 'This email is already linked to another sign-in method.';
    case 'popup-closed-by-user':
    case 'sign_in_canceled':
      return 'Sign-in was cancelled.';
    case 'operation-not-allowed':
      return 'This sign-in method is turned off for the app.';
    default:
      return 'Something went wrong. Please try again.';
  }
}
