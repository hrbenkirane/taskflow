import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/models/task_model.dart';
import 'package:taskflow/widgets/task_card.dart';

void main() {
  group('TaskCard', () {
    final testTask = Task(
      id: '1',
      title: 'Test Task',
      description: 'A test task',
      priority: TaskPriority.high,
      status: TaskStatus.todo,
      category: 'Work',
    );

    Widget createTaskCard({Task? task}) {
      return MaterialApp(
        home: Scaffold(
          body: TaskCard(
            task: task ?? testTask,
            onTap: () {},
            onStatusToggle: () {},
            onDelete: () {},
          ),
        ),
      );
    }

    testWidgets('renders task title', (tester) async {
      await tester.pumpWidget(createTaskCard());
      expect(find.text('Test Task'), findsOneWidget);
    });

    testWidgets('renders category', (tester) async {
      await tester.pumpWidget(createTaskCard());
      expect(find.text('Work'), findsOneWidget);
    });

    testWidgets('shows check icon for completed tasks', (tester) async {
      final doneTask = testTask.copyWith(status: TaskStatus.done);
      await tester.pumpWidget(createTaskCard(task: doneTask));
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('applies strikethrough for completed tasks', (tester) async {
      final doneTask = testTask.copyWith(status: TaskStatus.done);
      await tester.pumpWidget(createTaskCard(task: doneTask));

      final titleWidget = tester.widget<Text>(find.text('Test Task'));
      expect(titleWidget.style?.decoration, TextDecoration.lineThrough);
    });

    testWidgets('is dismissible', (tester) async {
      await tester.pumpWidget(createTaskCard());
      expect(find.byType(Dismissible), findsOneWidget);
    });
  });
}
