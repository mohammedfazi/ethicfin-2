import 'package:ethinfin/data/models/task_model.dart';

abstract class TaskLocalDataSource {
  List<TaskModel> getAll();
  Future<void> save(TaskModel task);
  Future<void> delete(String id);
}

abstract class TaskRemoteDataSource {
  bool get isReady;
  Future<List<TaskModel>> fetchTasks();
  Future<void> createTask(TaskModel task);
  Future<void> updateTask(TaskModel task);
  Future<void> deleteTask(String id);
}
