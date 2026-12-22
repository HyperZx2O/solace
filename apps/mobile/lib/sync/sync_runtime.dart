import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'queue_item.dart';
import 'queue_store.dart';
import 'queue_worker.dart';

/// Single runtime owner for durable writes. `null` in tests and before boot.
class SyncRuntime {
  SyncRuntime({required this.store, required this.worker});

  final QueueStore store;
  final QueueWorker worker;

  Future<void> enqueue(QueueItem item) async {
    await store.enqueue(item);
    await worker.drain();
  }

  Future<void> retryRejected() async {
    await store.retryRejected();
    await worker.drain();
  }

  /// Call only after explicit user confirmation; rejected payloads are kept
  /// until then and are never silently discarded.
  Future<void> discardRejected() => store.discardRejected();
}

final syncRuntimeProvider = StateProvider<SyncRuntime?>((ref) => null);
