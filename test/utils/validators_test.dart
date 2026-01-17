import 'package:digimag/utils/auth_errors.dart';
import 'package:digimag/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('email', () {
    test('accepts normal addresses, with spaces trimmed', () {
      expect(Validators.email('reader@example.com'), isNull);
      expect(Validators.email('  first.last+news@mail.co.in '), isNull);
    });
    test('rejects empty and malformed addresses', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email(null), isNotNull);
      expect(Validators.email('reader@'), isNotNull);
      expect(Validators.email('reader@example'), isNotNull);
      expect(Validators.email('a b@example.com'), isNotNull);
    });
  });

  test('new password needs 8 characters with letters and numbers', () {
    expect(Validators.newPassword('abc12'), 'Use at least 8 characters');
    expect(Validators.newPassword('abcdefgh'), 'Use both letters and numbers');
    expect(Validators.newPassword('12345678'), 'Use both letters and numbers');
    expect(Validators.newPassword('news2026'), isNull);
  });

  test('sign-in password only needs to be present', () {
    expect(Validators.requiredPassword(''), isNotNull);
    expect(Validators.requiredPassword('x'), isNull);
  });

  test('name', () {
    expect(Validators.name('Riya'), isNull);
    expect(Validators.name("Anne-Marie O'Neil"), isNull);
    expect(Validators.name('R'), 'Name is too short');
    expect(Validators.name('Riya123'), 'Use letters only');
    expect(Validators.name('   '), 'Please enter your name');
  });

  test('message length', () {
    expect(Validators.message('short'), isNotNull);
    expect(Validators.message('This app is lovely to read.'), isNull);
    expect(Validators.message('x' * 1001), isNotNull);
  });

  test('auth error codes map to readable messages', () {
    expect(authErrorMessage('wrong-password'), contains('incorrect'));
    expect(authErrorMessage('invalid-credential'), contains('incorrect'));
    expect(authErrorMessage('email-already-in-use'), contains('already'));
    expect(authErrorMessage('network-request-failed'), contains('offline'));
    expect(authErrorMessage('something-new'), contains('try again'));
  });
}
