import 'package:flutter_test/flutter_test.dart';
import 'package:ethinfin/data/models/task_model.dart';
import 'package:ethinfin/providers/task_provider.dart';
import 'helpers/test_fakes.dart';

void main() {
  late FakeTaskLocalStorage local;
  late FakeTaskRemoteService remote;
  late TaskProvider provider;

  setUp(() {
    local = FakeTaskLocalStorage();
    remote = FakeTaskRemoteService();
    provider = TaskProvider(
      repository: buildRepository(local: local, remote: remote, online: false),
    );
  });

  test('loadTasks reads local tasks', () async {
    await local.save(buildTask(title: 'Saved task'));

    await provider.loadTasks();

    expect(provider.tasks, hasLength(1));
    expect(provider.tasks.first.title, 'Saved task');
    expect(provider.isLoading, isFalse);
  });

  test('createTask stores locally and syncs to remote', () async {
    provider = TaskProvider(
      repository: buildRepository(local: local, remote: remote),
    );
    await provider.createTask(
      title: '  New task  ',
      description: 'Details',
      priority: TaskPriority.high,
      dueDate: DateTime(2026, 8, 25),
    );

    expect(provider.tasks, hasLength(1));
    expect(provider.tasks.first.title, 'New task');
    expect(provider.tasks.first.syncStatus, SyncStatus.synced);
    expect(remote.items, hasLength(1));
  });

  test('createTask stays pending when offline', () async {
    provider = TaskProvider(
      repository: buildRepository(local: local, remote: remote, online: false),
    );

    await provider.createTask(
      title: 'Offline task',
      description: 'Saved on device',
      priority: TaskPriority.low,
      dueDate: DateTime(2026, 8, 25),
    );

    expect(provider.tasks.first.syncStatus, SyncStatus.pendingCreate);
    expect(remote.items, isEmpty);
    expect(provider.isOnline, isFalse);
  });

  test('updateTask changes title and marks pending then syncs', () async {
    provider = TaskProvider(
      repository: buildRepository(local: local, remote: remote),
    );
    await local.save(buildTask(syncStatus: SyncStatus.synced));
    remote.items['1'] = buildTask();
    await provider.loadTasks();

    await provider.updateTask(
      provider.tasks.first.copyWith(title: 'Edited'),
    );

    expect(provider.tasks.first.title, 'Edited');
    expect(provider.tasks.first.syncStatus, SyncStatus.synced);
    expect(remote.items['1']!.title, 'Edited');
  });

  test('toggleCompleted flips the status', () async {
    await local.save(buildTask(isCompleted: false));
    await provider.loadTasks();

    await provider.toggleCompleted('1');

    expect(provider.tasks.first.isCompleted, isTrue);

    await provider.toggleCompleted('1');

    expect(provider.tasks.first.isCompleted, isFalse);
  });

  test('deleteTask removes a pending create without remote call', () async {
    await local.save(buildTask(syncStatus: SyncStatus.pendingCreate));
    await provider.loadTasks();

    await provider.deleteTask('1');

    expect(provider.tasks, isEmpty);
    expect(local.items, isEmpty);
    expect(remote.items, isEmpty);
  });

  test('deleteTask marks synced task as pending delete then removes it', () async {
    provider = TaskProvider(
      repository: buildRepository(local: local, remote: remote),
    );
    await local.save(buildTask(syncStatus: SyncStatus.synced));
    remote.items['1'] = buildTask();
    await provider.loadTasks();

    await provider.deleteTask('1');

    expect(provider.visibleTasks, isEmpty);
    expect(local.items.containsKey('1'), isFalse);
    expect(remote.items.containsKey('1'), isFalse);
  });

  test('search and filter run locally', () async {
    await local.save(buildTask(id: '1', title: 'Buy milk', isCompleted: false));
    await local.save(
      buildTask(id: '2', title: 'Buy eggs', isCompleted: true),
    );
    await local.save(
      buildTask(id: '3', title: 'Call mom', isCompleted: false),
    );
    await provider.loadTasks();

    provider.setSearchQuery('buy');
    expect(provider.visibleTasks.map((task) => task.id), ['1', '2']);

    provider.setFilter(TaskFilter.completed);
    expect(provider.visibleTasks.map((task) => task.id), ['2']);

    provider.setFilter(TaskFilter.pending);
    expect(provider.visibleTasks.map((task) => task.id), ['1']);

    provider.setFilter(TaskFilter.all);
    provider.setSearchQuery('');
    expect(provider.visibleTasks, hasLength(3));
  });

  test('sort by due date and priority', () async {
    await local.save(
      buildTask(
        id: 'late',
        title: 'Late',
        dueDate: DateTime(2026, 8, 30),
        priority: TaskPriority.low,
      ),
    );
    await local.save(
      buildTask(
        id: 'soon',
        title: 'Soon',
        dueDate: DateTime(2026, 8, 10),
        priority: TaskPriority.medium,
      ),
    );
    await local.save(
      buildTask(
        id: 'high',
        title: 'High',
        dueDate: DateTime(2026, 8, 20),
        priority: TaskPriority.high,
      ),
    );
    await provider.loadTasks();

    provider.setSort(TaskSort.dueDate);
    expect(provider.visibleTasks.map((task) => task.id), ['soon', 'high', 'late']);

    provider.setSort(TaskSort.priority);
    expect(provider.visibleTasks.map((task) => task.id), ['high', 'soon', 'late']);
  });

  test('pending delete is hidden from visibleTasks', () async {
    await local.save(buildTask(syncStatus: SyncStatus.pendingDelete));
    await provider.loadTasks();

    expect(provider.tasks, hasLength(1));
    expect(provider.visibleTasks, isEmpty);
  });
}
