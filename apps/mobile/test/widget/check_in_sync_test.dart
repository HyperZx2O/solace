import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solace/features/home/task_checkin_sheets.dart';
import 'package:solace/l10n/app_localizations.dart';
import 'package:solace/l10n/app_localizations_en.dart';
import 'package:solace/sync/queue_item.dart';
import 'package:solace/sync/queue_store.dart';
import 'package:solace/sync/queue_worker.dart';
import 'package:solace/sync/sync_runtime.dart';

class _RecordingSyncRuntime implements SyncRuntime {
  final items = <QueueItem>[];

  @override
  Future<void> enqueue(QueueItem item) async => items.add(item);

  @override
  Future<void> retryRejected() async {}

  @override
  Future<void> discardRejected() async {}

  @override
  QueueStore get store => throw UnimplementedError();

  @override
  QueueWorker get worker => throw UnimplementedError();
}

void main() {
  testWidgets('check-in sends safe mood data to the durable queue', (
    tester,
  ) async {
    final runtime = _RecordingSyncRuntime();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [syncRuntimeProvider.overrideWith((ref) => runtime)],
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(body: const CheckInSheet()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Low'));
    await tester.pump();
    await tester.tap(find.text(AppLocalizationsEn().accountContinue));
    await tester.pumpAndSettle();

    expect(runtime.items, hasLength(1));
    expect(runtime.items.single.kind, 'check_in');
    expect(runtime.items.single.payload, contains('"mood":1'));
    expect(runtime.items.single.payload, contains('"feelingWords":["Low"]'));
  });
}
