import 'package:flutter_test/flutter_test.dart';
import 'package:solace/data/local/database.dart';
import 'package:solace/sync/drift_queue_store.dart';
import 'package:solace/sync/queue_item.dart';
import 'package:solace/sync/queue_worker.dart';
import 'package:solace/sync/sender.dart';

class _FailingSender implements Sender {
  @override
  Future<DateTime?> serverTime() async => null;

  @override
  Future<SendOutcome> send(QueueItem item) async => throw StateError('offline');
}

void main() {
  test('queue persists, retries with backoff and completes', () async {
    final db = AppDatabase.memory();
    final store = DriftSyncQueueStore(db);
    final item = QueueItem(
      clientId: newClientId(),
      kind: 'consent',
      payload: queuePayload(<String, dynamic>{
        'item': 'journal_storage',
        'granted': true,
      }),
      clientCreatedAt: DateTime.utc(2026),
    );
    await store.enqueue(item);
    expect((await store.pendingOrdered()).length, 1);

    final worker = QueueWorker(store: store, sender: _FailingSender());
    await worker.drain();
    final retried = (await store.pendingOrdered()).single;
    expect(retried.attempts, 1);
    expect(retried.nextAttemptAt, isNotNull);
    expect(retried.status, 'pending');

    // Not due yet: the worker leaves it alone.
    await worker.drain();
    expect((await store.pendingOrdered()).single.attempts, 1);

    await store.markDone(retried.clientId);
    expect(await store.pendingOrdered(), isEmpty);
    db.close();
  });

  test('client ids are unique and UUID shaped', () {
    final ids = <String>{};
    for (var i = 0; i < 100; i++) {
      final id = newClientId();
      expect(id.length, 36);
      expect(ids.add(id), isTrue);
    }
  });
}
