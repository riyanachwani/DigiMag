/// Form validators shared by the sign-in, register, reset, contact and
/// feedback forms. Each returns an error message, or null when valid.
class Validators {
  Validators._();

  static final RegExp _email = RegExp(
      r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$");

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your email';
    if (!_email.hasMatch(v)) return 'Please enter a valid email';
    return null;
  }

  /// Sign-in only checks that a password was typed; the server decides.
  static String? requiredPassword(String? value) {
    if (value == null || value.isEmpty) return 'Please enter your password';
    return null;
  }

  /// Rules for a new password.
  static String? newPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please choose a password';
    if (v.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'[0-9]').hasMatch(v)) {
      return 'Use both letters and numbers';
    }
    return null;
  }

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your name';
    if (v.length < 2) return 'Name is too short';
    if (v.length > 50) return 'Name is too long';
    if (!RegExp(r"^[\p{L} .'-]+$", unicode: true).hasMatch(v)) {
      return 'Use letters only';
    }
    return null;
  }

  static String? message(String? value, {int min = 10, int max = 1000}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please write a message';
    if (v.length < min) return 'Please write at least $min characters';
    if (v.length > max) return 'Please keep it under $max characters';
    return null;
  }
}
