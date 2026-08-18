import 'package:ethinfin/data/models/task_model.dart';
import 'package:ethinfin/core/utils/network_helper.dart';
import 'package:ethinfin/data/sources/task_data_sources.dart';

class TaskRepository {
  TaskRepository({
    required this.local,
    required this.remote,
    this.checkNetwork,
  });

  final TaskLocalDataSource local;
  final TaskRemoteDataSource remote;
  final Future<bool> Function()? checkNetwork;

  Future<bool> hasNetwork() {
    if (checkNetwork != null) {
      return checkNetwork!();
    }
    return NetworkHelper.hasNetwork();
  }

  List<TaskModel> loadLocalTasks() {
    return local.getAll();
  }

  Future<void> upsertLocal(TaskModel task) {
    return local.save(task);
  }

  Future<void> removeLocal(String id) {
    return local.delete(id);
  }

  Future<void> sync() async {
    final online = await hasNetwork();
    if (!online || !remote.isReady) return;

    final localTasks = local.getAll();

    for (final task in localTasks) {
      try {
        if (task.syncStatus == SyncStatus.pendingCreate) {
          await remote.createTask(task);
          await local.save(task.copyWith(syncStatus: SyncStatus.synced));
        } else if (task.syncStatus == SyncStatus.pendingUpdate) {
          await remote.updateTask(task);
          await local.save(task.copyWith(syncStatus: SyncStatus.synced));
        } else if (task.syncStatus == SyncStatus.pendingDelete) {
          await remote.deleteTask(task.id);
          await local.delete(task.id);
        }
      } catch (_) {}
    }

    final remoteTasks = await remote.fetchTasks();
    final latestLocal = local.getAll();
    final localMap = {for (final task in latestLocal) task.id: task};

    for (final remoteTask in remoteTasks) {
      final existing = localMap[remoteTask.id];
      if (existing == null) {
        await local.save(remoteTask);
      } else if (existing.syncStatus == SyncStatus.synced) {
        await local.save(remoteTask);
      }
    }

    final remoteIds = remoteTasks.map((task) => task.id).toSet();
    for (final task in local.getAll()) {
      if (task.syncStatus == SyncStatus.synced && !remoteIds.contains(task.id)) {
        await local.delete(task.id);
      }
    }
  }
}
