import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ethinfin/data/models/task_model.dart';

void main() {
  final task = TaskModel(
    id: '1',
    title: 'Write report',
    description: 'Finish the weekly report',
    priority: TaskPriority.high,
    dueDate: DateTime(2026, 8, 20),
    isCompleted: false,
    createdAt: DateTime(2026, 8, 18),
    updatedAt: DateTime(2026, 8, 18, 10),
    syncStatus: SyncStatus.pendingCreate,
  );

  test('json round trip keeps task values', () {
    final decoded = TaskModel.fromJson(task.toJson());

    expect(decoded.id, '1');
    expect(decoded.title, 'Write report');
    expect(decoded.description, 'Finish the weekly report');
    expect(decoded.priority, TaskPriority.high);
    expect(decoded.dueDate, DateTime(2026, 8, 20));
    expect(decoded.isCompleted, false);
    expect(decoded.syncStatus, SyncStatus.pendingCreate);
  });

  test('copyWith only updates given fields', () {
    final updated = task.copyWith(
      title: 'Updated report',
      isCompleted: true,
      syncStatus: SyncStatus.pendingUpdate,
    );

    expect(updated.id, '1');
    expect(updated.title, 'Updated report');
    expect(updated.isCompleted, true);
    expect(updated.priority, TaskPriority.high);
    expect(updated.syncStatus, SyncStatus.pendingUpdate);
  });

  test('priority rank and label match the priority', () {
    expect(task.copyWith(priority: TaskPriority.high).priorityRank, 3);
    expect(task.copyWith(priority: TaskPriority.medium).priorityRank, 2);
    expect(task.copyWith(priority: TaskPriority.low).priorityRank, 1);
    expect(task.copyWith(priority: TaskPriority.high).priorityLabel, 'High');
  });

  test('fromJson falls back to medium priority and synced status', () {
    final decoded = TaskModel.fromJson({
      'id': '2',
      'title': 'Task',
      'description': 'Desc',
      'priority': 'unknown',
      'dueDate': '2026-08-21T00:00:00.000',
      'isCompleted': true,
      'createdAt': '2026-08-18T00:00:00.000',
      'updatedAt': null,
      'syncStatus': 'unknown',
    });

    expect(decoded.priority, TaskPriority.medium);
    expect(decoded.syncStatus, SyncStatus.synced);
    expect(decoded.isCompleted, true);
    expect(decoded.updatedAt, isNull);
  });

  test('fromFirestore maps document data and marks task as synced', () {
    final decoded = TaskModel.fromFirestore('doc-9', {
      'title': 'Cloud task',
      'description': 'From firestore',
      'priority': 'low',
      'dueDate': Timestamp.fromDate(DateTime(2026, 9, 1)),
      'isCompleted': true,
      'createdAt': Timestamp.fromDate(DateTime(2026, 8, 1)),
      'updatedAt': Timestamp.fromDate(DateTime(2026, 8, 2)),
    });

    expect(decoded.id, 'doc-9');
    expect(decoded.title, 'Cloud task');
    expect(decoded.priority, TaskPriority.low);
    expect(decoded.isCompleted, true);
    expect(decoded.syncStatus, SyncStatus.synced);
    expect(decoded.dueDate, DateTime(2026, 9, 1));
  });

  test('toFirestore does not include local sync status', () {
    final map = task.toFirestore();

    expect(map.containsKey('syncStatus'), isFalse);
    expect(map['title'], 'Write report');
    expect(map['priority'], 'high');
    expect(map['isCompleted'], false);
  });
}
