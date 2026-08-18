import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:ethinfin/core/utils/network_helper.dart';
import 'package:ethinfin/data/models/task_model.dart';
import 'package:ethinfin/data/repositories/task_repository.dart';

class TaskProvider extends ChangeNotifier {
  TaskProvider({required this.repository});

  final TaskRepository repository;
  final Uuid _uuid = const Uuid();

  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  bool _isSyncing = false;
  bool _isOnline = true;
  String? _error;
  String _searchQuery = '';
  TaskFilter _filter = TaskFilter.all;
  TaskSort _sort = TaskSort.dueDate;

  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  bool get isOnline => _isOnline;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  TaskFilter get filter => _filter;
  TaskSort get sort => _sort;

  int get pendingSyncCount {
    return _tasks.where((task) => task.syncStatus != SyncStatus.synced).length;
  }

  List<TaskModel> get visibleTasks {
    Iterable<TaskModel> list = _tasks.where(
      (task) => task.syncStatus != SyncStatus.pendingDelete,
    );

    if (_filter == TaskFilter.completed) {
      list = list.where((task) => task.isCompleted);
    } else if (_filter == TaskFilter.pending) {
      list = list.where((task) => !task.isCompleted);
    }

    final query = _searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((task) => task.title.toLowerCase().contains(query));
    }

    final result = list.toList();
    result.sort((a, b) {
      if (_sort == TaskSort.priority) {
        return b.priorityRank.compareTo(a.priorityRank);
      }
      return a.dueDate.compareTo(b.dueDate);
    });
    return result;
  }

  TaskModel? taskById(String id) {
    try {
      return _tasks.firstWhere((task) => task.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> init() async {
    _listenToNetwork();
    await loadTasks();
  }

  void _listenToNetwork() {
    Connectivity().onConnectivityChanged.listen((result) {
      final online = NetworkHelper.isOnline(result);
      _isOnline = online;
      notifyListeners();
      if (online) {
        syncTasks();
      }
    });
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _isOnline = await repository.hasNetwork();
      _tasks = repository.loadLocalTasks();
      notifyListeners();
      await syncTasks();
    } catch (e) {
      _tasks = repository.loadLocalTasks();
      if (_tasks.isEmpty) {
        _error = 'Could not load tasks. Please try again.';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> syncTasks() async {
    if (_isSyncing) return;

    _isSyncing = true;
    notifyListeners();

    try {
      _isOnline = await repository.hasNetwork();
      if (_isOnline) {
        await repository.sync();
        _tasks = repository.loadLocalTasks();
        _error = null;
      }
    } catch (_) {
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime dueDate,
  }) async {
    final task = TaskModel(
      id: _uuid.v4(),
      title: title.trim(),
      description: description.trim(),
      priority: priority,
      dueDate: dueDate,
      isCompleted: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      syncStatus: SyncStatus.pendingCreate,
    );

    _tasks = [..._tasks, task];
    notifyListeners();
    await repository.upsertLocal(task);
    await syncTasks();
  }

  Future<void> updateTask(TaskModel updated) async {
    final nextStatus = updated.syncStatus == SyncStatus.pendingCreate
        ? SyncStatus.pendingCreate
        : SyncStatus.pendingUpdate;

    final task = updated.copyWith(
      updatedAt: DateTime.now(),
      syncStatus: nextStatus,
    );

    _replaceTask(task);
    await repository.upsertLocal(task);
    await syncTasks();
  }

  Future<void> deleteTask(String id) async {
    final current = taskById(id);
    if (current == null) return;

    if (current.syncStatus == SyncStatus.pendingCreate) {
      _tasks = _tasks.where((task) => task.id != id).toList();
      notifyListeners();
      await repository.removeLocal(id);
      return;
    }

    final task = current.copyWith(syncStatus: SyncStatus.pendingDelete);
    _replaceTask(task);
    await repository.upsertLocal(task);
    await syncTasks();
  }

  Future<void> toggleCompleted(String id) async {
    final current = taskById(id);
    if (current == null) return;

    await updateTask(current.copyWith(isCompleted: !current.isCompleted));
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setFilter(TaskFilter value) {
    _filter = value;
    notifyListeners();
  }

  void setSort(TaskSort value) {
    _sort = value;
    notifyListeners();
  }

  void _replaceTask(TaskModel task) {
    _tasks = _tasks.map((item) => item.id == task.id ? task : item).toList();
    notifyListeners();
  }
}
