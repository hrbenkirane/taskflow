import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/task_model.dart';
import '../../providers/task_provider.dart';
import '../../utils/date_formatter.dart';

class TaskDetailScreen extends StatelessWidget {
  final Task task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final currentTask = taskProvider.allTasks.firstWhere(
      (t) => t.id == task.id,
      orElse: () => task,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _showEditDialog(context, currentTask),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context, taskProvider),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status chip
            Row(
              children: [
                _buildStatusChip(context, currentTask),
                const SizedBox(width: 8),
                _buildPriorityChip(currentTask.priority),
                const Spacer(),
                Chip(
                  avatar: const Icon(Icons.category, size: 16),
                  label: Text(currentTask.category),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Title
            Text(
              currentTask.title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            // Dates
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Created ${DateFormatter.formatRelative(currentTask.createdAt)}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            if (currentTask.dueDate != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.event, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    DateFormatter.formatDueDate(currentTask.dueDate),
                    style: TextStyle(
                      color: currentTask.dueDate!.isBefore(DateTime.now())
                          ? Colors.red
                          : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            // Description
            if (currentTask.description.isNotEmpty) ...[
              Text(
                'Description',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                currentTask.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
            ],
            // Image
            if (currentTask.imagePath != null) ...[
              Text(
                'Attachment',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(currentTask.imagePath!),
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            const SizedBox(height: 32),
            // Action buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => taskProvider.toggleTaskStatus(currentTask),
                icon: Icon(currentTask.status == TaskStatus.done
                    ? Icons.replay
                    : Icons.check),
                label: Text(currentTask.status == TaskStatus.done
                    ? 'Reopen Task'
                    : currentTask.status == TaskStatus.todo
                        ? 'Start Task'
                        : 'Complete Task'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, Task task) {
    final colors = {
      TaskStatus.todo: Colors.grey,
      TaskStatus.inProgress: Colors.orange,
      TaskStatus.done: Colors.green,
    };
    final labels = {
      TaskStatus.todo: 'To Do',
      TaskStatus.inProgress: 'In Progress',
      TaskStatus.done: 'Done',
    };
    return Chip(
      label: Text(labels[task.status]!,
          style: const TextStyle(color: Colors.white)),
      backgroundColor: colors[task.status],
    );
  }

  Widget _buildPriorityChip(TaskPriority priority) {
    final colors = [Colors.green, Colors.blue, Colors.orange, Colors.red];
    final labels = ['Low', 'Medium', 'High', 'Urgent'];
    return Chip(
      label: Text(labels[priority.index]),
      backgroundColor: colors[priority.index].withValues(alpha: 0.2),
      side: BorderSide.none,
    );
  }

  void _showEditDialog(BuildContext context, Task task) {
    final titleController = TextEditingController(text: task.title);
    final descController = TextEditingController(text: task.description);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Task'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TaskProvider>().updateTask(
                    task.copyWith(
                      title: titleController.text.trim(),
                      description: descController.text.trim(),
                    ),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, TaskProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteTask(task.id);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
