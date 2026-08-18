import 'package:ethinfin/data/models/task_model.dart';
import 'package:ethinfin/data/repositories/task_repository.dart';
import 'package:ethinfin/data/sources/task_data_sources.dart';

TaskModel buildTask({
  String id = '1',
  String title = 'Buy milk',
  String description = 'From the store',
  TaskPriority priority = TaskPriority.medium,
  DateTime? dueDate,
  bool isCompleted = false,
  DateTime? createdAt,
  SyncStatus syncStatus = SyncStatus.synced,
}) {
  return TaskModel(
    id: id,
    title: title,
    description: description,
    priority: priority,
    dueDate: dueDate ?? DateTime(2026, 8, 20),
    isCompleted: isCompleted,
    createdAt: createdAt ?? DateTime(2026, 8, 18),
    updatedAt: DateTime(2026, 8, 18),
    syncStatus: syncStatus,
  );
}

class FakeTaskLocalStorage implements TaskLocalDataSource {
  final Map<String, TaskModel> items = {};

  @override
  List<TaskModel> getAll() => items.values.toList();

  @override
  Future<void> save(TaskModel task) async {
    items[task.id] = task;
  }

  @override
  Future<void> delete(String id) async {
    items.remove(id);
  }
}

class FakeTaskRemoteService implements TaskRemoteDataSource {
  FakeTaskRemoteService({this.isReady = true});

  @override
  bool isReady;

  final Map<String, TaskModel> items = {};

  @override
  Future<List<TaskModel>> fetchTasks() async {
    return items.values
        .map((task) => task.copyWith(syncStatus: SyncStatus.synced))
        .toList();
  }

  @override
  Future<void> createTask(TaskModel task) async {
    items[task.id] = task.copyWith(syncStatus: SyncStatus.synced);
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    items[task.id] = task.copyWith(syncStatus: SyncStatus.synced);
  }

  @override
  Future<void> deleteTask(String id) async {
    items.remove(id);
  }
}

TaskRepository buildRepository({
  FakeTaskLocalStorage? local,
  FakeTaskRemoteService? remote,
  bool online = true,
}) {
  return TaskRepository(
    local: local ?? FakeTaskLocalStorage(),
    remote: remote ?? FakeTaskRemoteService(),
    checkNetwork: () async => online,
  );
}
