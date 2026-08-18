import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:ethinfin/data/models/task_model.dart';
import 'package:ethinfin/data/sources/task_data_sources.dart';

class TaskLocalStorage implements TaskLocalDataSource {
  static const String boxName = 'tasks';

  Box<String> get _box => Hive.box<String>(boxName);

  static Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox<String>(boxName);
    }
  }

  List<TaskModel> getAll() {
    return _box.values.map((raw) {
      return TaskModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }).toList();
  }

  Future<void> save(TaskModel task) async {
    await _box.put(task.id, jsonEncode(task.toJson()));
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> saveAll(List<TaskModel> tasks) async {
    final entries = <String, String>{};
    for (final task in tasks) {
      entries[task.id] = jsonEncode(task.toJson());
    }
    await _box.putAll(entries);
  }
}
