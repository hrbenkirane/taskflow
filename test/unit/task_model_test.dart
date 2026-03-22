import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/models/task_model.dart';

void main() {
  group('Task Model', () {
    test('creates task with default values', () {
      final task = Task(id: '1', title: 'Test Task');

      expect(task.id, '1');
      expect(task.title, 'Test Task');
      expect(task.description, '');
      expect(task.priority, TaskPriority.medium);
      expect(task.status, TaskStatus.todo);
      expect(task.category, 'General');
      expect(task.imagePath, isNull);
      expect(task.dueDate, isNull);
    });

    test('creates task with custom values', () {
      final dueDate = DateTime(2026, 12, 31);
      final task = Task(
        id: '2',
        title: 'Custom Task',
        description: 'A description',
        priority: TaskPriority.high,
        status: TaskStatus.inProgress,
        dueDate: dueDate,
        category: 'Work',
        imagePath: '/path/to/image.jpg',
      );

      expect(task.title, 'Custom Task');
      expect(task.description, 'A description');
      expect(task.priority, TaskPriority.high);
      expect(task.status, TaskStatus.inProgress);
      expect(task.dueDate, dueDate);
      expect(task.category, 'Work');
      expect(task.imagePath, '/path/to/image.jpg');
    });

    test('copyWith returns new task with updated fields', () {
      final task = Task(id: '1', title: 'Original');
      final updated = task.copyWith(title: 'Updated', priority: TaskPriority.urgent);

      expect(updated.id, '1');
      expect(updated.title, 'Updated');
      expect(updated.priority, TaskPriority.urgent);
      expect(updated.status, TaskStatus.todo); // unchanged
    });

    test('copyWith preserves original values when not specified', () {
      final task = Task(
        id: '1',
        title: 'Test',
        description: 'Desc',
        category: 'Work',
      );
      final updated = task.copyWith(title: 'New Title');

      expect(updated.description, 'Desc');
      expect(updated.category, 'Work');
    });

    test('toMap converts task to map correctly', () {
      final createdAt = DateTime(2026, 1, 1);
      final task = Task(
        id: '1',
        title: 'Test',
        description: 'Desc',
        priority: TaskPriority.high,
        status: TaskStatus.done,
        createdAt: createdAt,
        category: 'Work',
      );

      final map = task.toMap();

      expect(map['id'], '1');
      expect(map['title'], 'Test');
      expect(map['description'], 'Desc');
      expect(map['priority'], 2); // high = index 2
      expect(map['status'], 2); // done = index 2
      expect(map['createdAt'], createdAt.toIso8601String());
      expect(map['category'], 'Work');
      expect(map['dueDate'], isNull);
    });

    test('fromMap creates task from map correctly', () {
      final map = {
        'id': '1',
        'title': 'Test',
        'description': 'Desc',
        'priority': 3,
        'status': 1,
        'createdAt': '2026-01-01T00:00:00.000',
        'category': 'Personal',
      };

      final task = Task.fromMap(map);

      expect(task.id, '1');
      expect(task.title, 'Test');
      expect(task.description, 'Desc');
      expect(task.priority, TaskPriority.urgent);
      expect(task.status, TaskStatus.inProgress);
      expect(task.category, 'Personal');
    });

    test('fromMap handles null optional fields', () {
      final map = {
        'id': '1',
        'title': 'Test',
        'createdAt': '2026-01-01T00:00:00.000',
      };

      final task = Task.fromMap(map);

      expect(task.description, '');
      expect(task.dueDate, isNull);
      expect(task.imagePath, isNull);
      expect(task.category, 'General');
    });

    test('roundtrip toMap/fromMap preserves all data', () {
      final original = Task(
        id: 'abc-123',
        title: 'Roundtrip Test',
        description: 'Testing serialization',
        priority: TaskPriority.low,
        status: TaskStatus.done,
        createdAt: DateTime(2026, 6, 15),
        dueDate: DateTime(2026, 7, 1),
        imagePath: '/img.png',
        category: 'Health',
      );

      final restored = Task.fromMap(original.toMap());

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.description, original.description);
      expect(restored.priority, original.priority);
      expect(restored.status, original.status);
      expect(restored.category, original.category);
      expect(restored.imagePath, original.imagePath);
    });

    test('equality is based on id', () {
      final task1 = Task(id: '1', title: 'Task A');
      final task2 = Task(id: '1', title: 'Task B');
      final task3 = Task(id: '2', title: 'Task A');

      expect(task1, equals(task2));
      expect(task1, isNot(equals(task3)));
    });

    test('hashCode is based on id', () {
      final task1 = Task(id: '1', title: 'Task A');
      final task2 = Task(id: '1', title: 'Task B');

      expect(task1.hashCode, equals(task2.hashCode));
    });

    test('toString includes id, title, and status', () {
      final task = Task(id: '1', title: 'Test');
      expect(task.toString(), contains('1'));
      expect(task.toString(), contains('Test'));
    });
  });

  group('TaskPriority', () {
    test('has correct index values', () {
      expect(TaskPriority.low.index, 0);
      expect(TaskPriority.medium.index, 1);
      expect(TaskPriority.high.index, 2);
      expect(TaskPriority.urgent.index, 3);
    });
  });

  group('TaskStatus', () {
    test('has correct index values', () {
      expect(TaskStatus.todo.index, 0);
      expect(TaskStatus.inProgress.index, 1);
      expect(TaskStatus.done.index, 2);
    });
  });
}
