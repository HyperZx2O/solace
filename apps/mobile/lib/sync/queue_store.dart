import 'queue_item.dart';

/// Storage seam over the three drift queue tables. Implemented in Phase 7
/// wiring; tests use a fake.
abstract class QueueStore {
  Future<void> enqueue(QueueItem item);
  Future<List<QueueItem>> pendingOrdered();
  Future<void> markInFlight(String clientId);
  Future<void> markDone(String clientId);
  Future<void> markRejected(String clientId);
  Future<void> resetInFlight();
  Future<void> updateSkew(String clientId, int skewSeconds);

  /// Schedules another attempt after a transient failure.
  Future<void> retry(String clientId, int attempts, DateTime nextAttemptAt);

  /// User-initiated replay of permanently rejected rows. Rejected data is
  /// retained until someone chooses to retry or discard it.
  Future<void> retryRejected();

  /// User-confirmed removal of permanently rejected rows.
  Future<void> discardRejected();
}
