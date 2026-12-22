import 'package:drift/drift.dart';

import '../data/local/database.dart';
import 'queue_item.dart';
import 'queue_store.dart';

/// Production queue backed by the encrypted SQLCipher database.
class DriftSyncQueueStore implements QueueStore {
  DriftSyncQueueStore(this.db);

  final AppDatabase db;

  @override
  Future<void> enqueue(QueueItem item) => db
      .into(db.syncQueue)
      .insert(
        SyncQueueCompanion.insert(
          clientId: item.clientId,
          kind: item.kind,
          payload: item.payload,
          clientCreatedAt: item.clientCreatedAt,
          attempts: Value(item.attempts),
          nextAttemptAt: Value(item.nextAttemptAt),
          status: Value(item.status),
          clockSkewSeconds: Value(item.clockSkewSeconds),
        ),
        mode: InsertMode.insertOrReplace,
      );

  @override
  Future<List<QueueItem>> pendingOrdered() async {
    final rows =
        await (db.select(db.syncQueue)
              ..where((t) => t.status.isIn(<String>['pending', 'in_flight']))
              ..orderBy([(t) => OrderingTerm.asc(t.clientCreatedAt)]))
            .get();
    return rows
        .map(
          (r) => QueueItem(
            clientId: r.clientId,
            kind: r.kind,
            payload: r.payload,
            clientCreatedAt: r.clientCreatedAt,
            attempts: r.attempts,
            nextAttemptAt: r.nextAttemptAt,
            status: r.status,
            clockSkewSeconds: r.clockSkewSeconds,
          ),
        )
        .toList();
  }

  @override
  Future<void> markInFlight(String clientId) =>
      _setStatus(clientId, 'in_flight');

  @override
  Future<void> markDone(String clientId) => _setStatus(clientId, 'done');

  @override
  Future<void> markRejected(String clientId) =>
      _setStatus(clientId, 'rejected');

  Future<void> _setStatus(String clientId, String status) =>
      (db.update(db.syncQueue)..where((t) => t.clientId.equals(clientId)))
          .write(SyncQueueCompanion(status: Value(status)));

  @override
  Future<void> resetInFlight() =>
      (db.update(db.syncQueue)..where((t) => t.status.equals('in_flight')))
          .write(const SyncQueueCompanion(status: Value('pending')));

  @override
  Future<void> updateSkew(String clientId, int skewSeconds) =>
      (db.update(db.syncQueue)..where((t) => t.clientId.equals(clientId)))
          .write(SyncQueueCompanion(clockSkewSeconds: Value(skewSeconds)));

  @override
  Future<void> retry(String clientId, int attempts, DateTime nextAttemptAt) =>
      (db.update(
        db.syncQueue,
      )..where((t) => t.clientId.equals(clientId))).write(
        SyncQueueCompanion(
          status: const Value('pending'),
          attempts: Value(attempts),
          nextAttemptAt: Value(nextAttemptAt),
        ),
      );

  @override
  Future<void> retryRejected() =>
      (db.update(
        db.syncQueue,
      )..where((t) => t.status.equals('rejected'))).write(
        const SyncQueueCompanion(
          status: Value('pending'),
          attempts: Value(0),
          nextAttemptAt: Value<DateTime?>(null),
        ),
      );

  @override
  Future<void> discardRejected() =>
      (db.delete(db.syncQueue)..where((t) => t.status.equals('rejected'))).go();
}
