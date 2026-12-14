import 'package:flutter_test/flutter_test.dart';
import 'package:volunteer_app/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('anna@gmail.com'), isNull);
    });

    test('newPassword requires 8+ chars, a letter and a digit', () {
      expect(Validators.newPassword('short1'), 'At least 8 characters');
      expect(Validators.newPassword('onlyletters'), isNotNull);
      expect(Validators.newPassword('secret123'), isNull);
    });

    test('name', () {
      expect(Validators.name('A'), isNotNull);
      expect(Validators.name('Nazarii'), isNull);
    });
  });
}
