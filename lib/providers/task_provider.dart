import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import '../services/database_service.dart';
import 'package:uuid/uuid.dart';

class TaskProvider extends ChangeNotifier {
  final DatabaseService _dbService;
  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  TaskStatus? _statusFilter;
  String _sortOrder = 'date';

  TaskProvider({DatabaseService? dbService})
      : _dbService = dbService ?? DatabaseService();

  List<Task> get tasks => _filteredAndSortedTasks;
  List<Task> get allTasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  TaskStatus? get statusFilter => _statusFilter;
  String get sortOrder => _sortOrder;

  int get totalTasks => _tasks.length;
  int get completedTasks =>
      _tasks.where((t) => t.status == TaskStatus.done).length;
  int get pendingTasks =>
      _tasks.where((t) => t.status == TaskStatus.todo).length;
  int get inProgressTasks =>
      _tasks.where((t) => t.status == TaskStatus.inProgress).length;

  double get completionRate =>
      totalTasks > 0 ? completedTasks / totalTasks : 0.0;

  List<Task> get _filteredAndSortedTasks {
    var filtered = List<Task>.from(_tasks);

    if (_statusFilter != null) {
      filtered = filtered.where((t) => t.status == _statusFilter).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered
          .where((t) =>
              t.title.toLowerCase().contains(query) ||
              t.description.toLowerCase().contains(query))
          .toList();
    }

    switch (_sortOrder) {
      case 'priority':
        filtered.sort((a, b) => b.priority.index.compareTo(a.priority.index));
        break;
      case 'title':
        filtered.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'date':
      default:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return filtered;
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tasks = await _dbService.getTasks();
    } catch (e) {
      _error = 'Failed to load tasks: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask({
    required String title,
    String description = '',
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueDate,
    String? imagePath,
    String category = 'General',
  }) async {
    final task = Task(
      id: const Uuid().v4(),
      title: title,
      description: description,
      priority: priority,
      dueDate: dueDate,
      imagePath: imagePath,
      category: category,
    );

    try {
      await _dbService.insertTask(task);
      _tasks.insert(0, task);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to add task: $e';
      notifyListeners();
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      await _dbService.updateTask(task);
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = task;
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to update task: $e';
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _dbService.deleteTask(id);
      _tasks.removeWhere((t) => t.id == id);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete task: $e';
      notifyListeners();
    }
  }

  Future<void> toggleTaskStatus(Task task) async {
    final newStatus = task.status == TaskStatus.done
        ? TaskStatus.todo
        : task.status == TaskStatus.todo
            ? TaskStatus.inProgress
            : TaskStatus.done;
    await updateTask(task.copyWith(status: newStatus));
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(TaskStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setSortOrder(String order) {
    _sortOrder = order;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
