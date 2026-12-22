import 'dart:convert';
import 'dart:math';

/// UUID v4-shaped id for idempotent writes. No extra dependency needed.
String newClientId() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

String queuePayload(Map<String, dynamic> data) => jsonEncode(data);

/// Device-originated queue item. One row per `clientId` (UUID).
class QueueItem {
  const QueueItem({
    required this.clientId,
    required this.kind,
    required this.payload,
    required this.clientCreatedAt,
    this.attempts = 0,
    this.nextAttemptAt,
    this.status = 'pending',
    this.clockSkewSeconds,
  });

  final String clientId;
  final String
  kind; // check_in | journal_entry | task_completion | survey_response
  final String payload; // JSON request body
  final DateTime clientCreatedAt;
  final int attempts;
  final DateTime? nextAttemptAt;
  final String status; // pending | in_flight | rejected
  final int? clockSkewSeconds;

  QueueItem copyWith({
    int? attempts,
    DateTime? nextAttemptAt,
    String? status,
    int? clockSkewSeconds,
  }) => QueueItem(
    clientId: clientId,
    kind: kind,
    payload: payload,
    clientCreatedAt: clientCreatedAt,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
    status: status ?? this.status,
    clockSkewSeconds: clockSkewSeconds ?? this.clockSkewSeconds,
  );
}
