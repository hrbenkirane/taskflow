import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/models/user_model.dart';

void main() {
  group('User Model', () {
    test('creates user with required fields', () {
      final user = User(id: '1', name: 'Rachid', email: 'rachid@test.com');

      expect(user.id, '1');
      expect(user.name, 'Rachid');
      expect(user.email, 'rachid@test.com');
      expect(user.avatarPath, isNull);
    });

    test('copyWith updates specified fields', () {
      final user = User(id: '1', name: 'Rachid', email: 'rachid@test.com');
      final updated = user.copyWith(name: 'Rachid B.');

      expect(updated.name, 'Rachid B.');
      expect(updated.email, 'rachid@test.com'); // unchanged
    });

    test('toMap converts to map correctly', () {
      final user = User(
        id: '1',
        name: 'Rachid',
        email: 'rachid@test.com',
        createdAt: DateTime(2026, 1, 1),
      );

      final map = user.toMap();

      expect(map['id'], '1');
      expect(map['name'], 'Rachid');
      expect(map['email'], 'rachid@test.com');
      expect(map['avatarPath'], isNull);
    });

    test('fromMap creates user correctly', () {
      final map = {
        'id': '1',
        'name': 'Rachid',
        'email': 'rachid@test.com',
        'createdAt': '2026-01-01T00:00:00.000',
      };

      final user = User.fromMap(map);

      expect(user.id, '1');
      expect(user.name, 'Rachid');
      expect(user.email, 'rachid@test.com');
    });

    test('roundtrip toMap/fromMap preserves data', () {
      final original = User(
        id: 'abc',
        name: 'Test User',
        email: 'test@example.com',
        avatarPath: '/avatar.png',
        createdAt: DateTime(2026, 3, 15),
      );

      final restored = User.fromMap(original.toMap());

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.email, original.email);
      expect(restored.avatarPath, original.avatarPath);
    });
  });
}
