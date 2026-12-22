import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:solace/core/crash_report.dart';

void main() {
  test('crash report keeps only type and timestamp', () {
    final report = CrashReport(type: 'StateError', at: '2026-12-08T00:00:00Z');
    final json =
        jsonDecode(jsonEncode(report.toJson())) as Map<String, dynamic>;
    expect(json.keys, <String>{'type', 'at'});
    expect(CrashReport.fromJson(json).type, 'StateError');
  });
}
