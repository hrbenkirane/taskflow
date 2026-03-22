import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/task_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final taskProvider = context.watch<TaskProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // Appearance
          _sectionHeader(context, 'Appearance'),
          SwitchListTile(
            title: const Text('Dark Mode'),
            subtitle: const Text('Toggle dark/light theme'),
            secondary: Icon(themeProvider.isDarkMode
                ? Icons.dark_mode
                : Icons.light_mode),
            value: themeProvider.isDarkMode,
            onChanged: (_) => themeProvider.toggleTheme(),
          ),
          const Divider(),
          // Tasks
          _sectionHeader(context, 'Tasks'),
          ListTile(
            leading: const Icon(Icons.sort),
            title: const Text('Default Sort Order'),
            subtitle: Text(taskProvider.sortOrder.toUpperCase()),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showSortDialog(context, taskProvider),
          ),
          const Divider(),
          // About
          _sectionHeader(context, 'About'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('TaskFlow'),
            subtitle: Text('Version 1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('Built with Flutter'),
            subtitle: const Text('A learning project showcasing mobile dev features'),
            onTap: () {},
          ),
          const Divider(),
          // Danger zone
          _sectionHeader(context, 'Data'),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Clear All Tasks',
                style: TextStyle(color: Colors.red)),
            onTap: () => _confirmClearAll(context, taskProvider),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  void _showSortDialog(BuildContext context, TaskProvider taskProvider) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Sort Order'),
        children: [
          SimpleDialogOption(
            onPressed: () {
              taskProvider.setSortOrder('date');
              Navigator.pop(ctx);
            },
            child: const Text('By Date'),
          ),
          SimpleDialogOption(
            onPressed: () {
              taskProvider.setSortOrder('priority');
              Navigator.pop(ctx);
            },
            child: const Text('By Priority'),
          ),
          SimpleDialogOption(
            onPressed: () {
              taskProvider.setSortOrder('title');
              Navigator.pop(ctx);
            },
            child: const Text('By Title'),
          ),
        ],
      ),
    );
  }

  void _confirmClearAll(BuildContext context, TaskProvider taskProvider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Tasks'),
        content: const Text(
            'This will permanently delete all tasks. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              for (final task in taskProvider.allTasks) {
                await taskProvider.deleteTask(task.id);
              }
              if (context.mounted) Navigator.pop(ctx);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }
}
