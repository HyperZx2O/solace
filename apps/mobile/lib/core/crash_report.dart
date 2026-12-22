import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Privacy-safe crash records. Only the error type and a timestamp are kept:
/// no message, no stack trace, no health content, no identifiers.
class CrashReport {
  const CrashReport({required this.type, required this.at});

  final String type;
  final String at;

  Map<String, dynamic> toJson() => <String, dynamic>{'type': type, 'at': at};

  static CrashReport fromJson(Map<String, dynamic> json) =>
      CrashReport(type: json['type'] as String, at: json['at'] as String);
}

class CrashReportStore {
  CrashReportStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const key = 'solace.crash_reports.v1';
  static const maxReports = 20;
  final FlutterSecureStorage _storage;

  Future<void> record(Object error) async {
    final existing = await read();
    final next = <CrashReport>[
      CrashReport(
        type: error.runtimeType.toString(),
        at: DateTime.now().toUtc().toIso8601String(),
      ),
      ...existing,
    ].take(maxReports).toList();
    await _storage.write(
      key: key,
      value: jsonEncode(next.map((r) => r.toJson()).toList()),
    );
  }

  Future<List<CrashReport>> read() async {
    final raw = await _storage.read(key: key);
    if (raw == null || raw.isEmpty) return <CrashReport>[];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CrashReport.fromJson)
          .toList();
    } catch (_) {
      return <CrashReport>[];
    }
  }
}
