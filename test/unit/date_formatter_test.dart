import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/utils/date_formatter.dart';

void main() {
  group('DateFormatter', () {
    test('formatDate returns correct format', () {
      final date = DateTime(2026, 3, 15);
      expect(DateFormatter.formatDate(date), 'Mar 15, 2026');
    });

    test('formatDateTime includes time', () {
      final date = DateTime(2026, 3, 15, 14, 30);
      expect(DateFormatter.formatDateTime(date), 'Mar 15, 2026 14:30');
    });

    test('formatRelative shows "Just now" for recent times', () {
      final now = DateTime.now();
      expect(DateFormatter.formatRelative(now), 'Just now');
    });

    test('formatRelative shows minutes ago', () {
      final fiveMinAgo = DateTime.now().subtract(const Duration(minutes: 5));
      expect(DateFormatter.formatRelative(fiveMinAgo), '5m ago');
    });

    test('formatRelative shows hours ago', () {
      final twoHoursAgo = DateTime.now().subtract(const Duration(hours: 2));
      expect(DateFormatter.formatRelative(twoHoursAgo), '2h ago');
    });

    test('formatRelative shows days ago', () {
      final threeDaysAgo = DateTime.now().subtract(const Duration(days: 3));
      expect(DateFormatter.formatRelative(threeDaysAgo), '3d ago');
    });

    test('formatRelative shows date for older than a week', () {
      final twoWeeksAgo = DateTime.now().subtract(const Duration(days: 14));
      final result = DateFormatter.formatRelative(twoWeeksAgo);
      expect(result, isNot(contains('ago')));
    });

    test('formatDueDate shows "No due date" for null', () {
      expect(DateFormatter.formatDueDate(null), 'No due date');
    });

    test('formatDueDate shows "Due today" for today', () {
      final today = DateTime.now().add(const Duration(hours: 1));
      expect(DateFormatter.formatDueDate(today), 'Due today');
    });

    test('formatDueDate shows "Due tomorrow"', () {
      final tomorrow = DateTime.now().add(const Duration(days: 1, hours: 1));
      expect(DateFormatter.formatDueDate(tomorrow), 'Due tomorrow');
    });

    test('formatDueDate shows overdue for past dates', () {
      final pastDate = DateTime.now().subtract(const Duration(days: 3));
      expect(DateFormatter.formatDueDate(pastDate), contains('Overdue'));
    });
  });
}
