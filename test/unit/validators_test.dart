import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/utils/validators.dart';

void main() {
  group('Validators', () {
    group('validateEmail', () {
      test('returns error for null', () {
        expect(Validators.validateEmail(null), isNotNull);
      });

      test('returns error for empty string', () {
        expect(Validators.validateEmail(''), isNotNull);
      });

      test('returns error for invalid email', () {
        expect(Validators.validateEmail('notanemail'), isNotNull);
        expect(Validators.validateEmail('missing@'), isNotNull);
        expect(Validators.validateEmail('@nodomain'), isNotNull);
      });

      test('returns null for valid email', () {
        expect(Validators.validateEmail('user@example.com'), isNull);
        expect(Validators.validateEmail('test.user@domain.co'), isNull);
      });
    });

    group('validatePassword', () {
      test('returns error for null', () {
        expect(Validators.validatePassword(null), isNotNull);
      });

      test('returns error for empty string', () {
        expect(Validators.validatePassword(''), isNotNull);
      });

      test('returns error for short password', () {
        expect(Validators.validatePassword('12345'), isNotNull);
      });

      test('returns null for valid password', () {
        expect(Validators.validatePassword('123456'), isNull);
        expect(Validators.validatePassword('longpassword'), isNull);
      });
    });

    group('validateName', () {
      test('returns error for null', () {
        expect(Validators.validateName(null), isNotNull);
      });

      test('returns error for empty string', () {
        expect(Validators.validateName(''), isNotNull);
      });

      test('returns error for single character', () {
        expect(Validators.validateName('A'), isNotNull);
      });

      test('returns null for valid name', () {
        expect(Validators.validateName('Rachid'), isNull);
        expect(Validators.validateName('AB'), isNull);
      });
    });

    group('validateTaskTitle', () {
      test('returns error for null', () {
        expect(Validators.validateTaskTitle(null), isNotNull);
      });

      test('returns error for empty string', () {
        expect(Validators.validateTaskTitle(''), isNotNull);
      });

      test('returns error for title over 100 characters', () {
        final longTitle = 'A' * 101;
        expect(Validators.validateTaskTitle(longTitle), isNotNull);
      });

      test('returns null for valid title', () {
        expect(Validators.validateTaskTitle('My Task'), isNull);
        expect(Validators.validateTaskTitle('A' * 100), isNull);
      });
    });
  });
}
