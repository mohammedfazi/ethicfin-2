import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:ethinfin/data/models/task_model.dart';
import 'package:ethinfin/data/sources/task_data_sources.dart';

class TaskFirestoreService implements TaskRemoteDataSource {
  static const String collectionName = 'tasks';

  bool get isReady => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _tasks {
    return FirebaseFirestore.instance.collection(collectionName);
  }

  Future<List<TaskModel>> fetchTasks() async {
    final snapshot = await _tasks.get();
    return snapshot.docs
        .map((doc) => TaskModel.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  Future<void> createTask(TaskModel task) async {
    await _tasks.doc(task.id).set(task.toFirestore());
  }

  Future<void> updateTask(TaskModel task) async {
    await _tasks.doc(task.id).update(task.toFirestore());
  }

  Future<void> deleteTask(String id) async {
    await _tasks.doc(id).delete();
  }
}
