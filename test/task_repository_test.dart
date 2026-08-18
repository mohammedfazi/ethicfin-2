import 'package:flutter_test/flutter_test.dart';
import 'package:ethinfin/data/models/task_model.dart';
import 'helpers/test_fakes.dart';

void main() {
  test('sync pushes pending create to remote and marks it synced', () async {
    final local = FakeTaskLocalStorage();
    final remote = FakeTaskRemoteService();
    final task = buildTask(syncStatus: SyncStatus.pendingCreate);
    await local.save(task);

    final repository = buildRepository(local: local, remote: remote);
    await repository.sync();

    expect(local.items[task.id]!.syncStatus, SyncStatus.synced);
    expect(remote.items.containsKey(task.id), isTrue);
  });

  test('sync does not call remote when offline', () async {
    final local = FakeTaskLocalStorage();
    final remote = FakeTaskRemoteService();
    await local.save(buildTask(syncStatus: SyncStatus.pendingCreate));

    final repository = buildRepository(
      local: local,
      remote: remote,
      online: false,
    );
    await repository.sync();

    expect(remote.items, isEmpty);
    expect(local.items['1']!.syncStatus, SyncStatus.pendingCreate);
  });

  test('sync does not call remote when firebase is not ready', () async {
    final local = FakeTaskLocalStorage();
    final remote = FakeTaskRemoteService(isReady: false);
    await local.save(buildTask(syncStatus: SyncStatus.pendingCreate));

    final repository = buildRepository(local: local, remote: remote);
    await repository.sync();

    expect(remote.items, isEmpty);
  });

  test('sync pulls remote tasks that are missing locally', () async {
    final local = FakeTaskLocalStorage();
    final remote = FakeTaskRemoteService();
    remote.items['cloud-1'] = buildTask(id: 'cloud-1', title: 'From cloud');

    final repository = buildRepository(local: local, remote: remote);
    await repository.sync();

    expect(local.items['cloud-1']!.title, 'From cloud');
  });

  test('sync keeps pending local edits instead of overwriting from remote', () async {
    final local = FakeTaskLocalStorage();
    final remote = FakeTaskRemoteService();
    await local.save(
      buildTask(
        title: 'Local edit',
        syncStatus: SyncStatus.pendingUpdate,
      ),
    );
    remote.items['1'] = buildTask(title: 'Remote title');

    final repository = buildRepository(local: local, remote: remote);
    await repository.sync();

    expect(local.items['1']!.title, 'Local edit');
    expect(local.items['1']!.syncStatus, SyncStatus.synced);
  });

  test('sync deletes remote and local for pending delete', () async {
    final local = FakeTaskLocalStorage();
    final remote = FakeTaskRemoteService();
    await local.save(buildTask(syncStatus: SyncStatus.pendingDelete));
    remote.items['1'] = buildTask();

    final repository = buildRepository(local: local, remote: remote);
    await repository.sync();

    expect(local.items.containsKey('1'), isFalse);
    expect(remote.items.containsKey('1'), isFalse);
  });

  test('sync removes local task that was deleted on remote', () async {
    final local = FakeTaskLocalStorage();
    final remote = FakeTaskRemoteService();
    await local.save(buildTask(syncStatus: SyncStatus.synced));

    final repository = buildRepository(local: local, remote: remote);
    await repository.sync();

    expect(local.items.containsKey('1'), isFalse);
  });
}
