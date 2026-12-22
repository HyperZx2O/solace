import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solace/core/platform/fast_exit.dart';
import 'package:solace/core/platform/notification_channels.dart';

void main() {
  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('Android notification channels are no-ops on Windows', () async {
    final plugin = FlutterLocalNotificationsPlugin();
    await expectLater(createNotificationChannels(plugin), completes);
  });

  testWidgets('fast exit uses the Windows runner channel', (tester) async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('solace/window'), (
          call,
        ) async {
          calls.add(call);
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('solace/window'), null);
    });

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: FastExitButton())),
    );

    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.byTooltip('Fast exit'), findsOneWidget);

    await tester.tap(find.byTooltip('Fast exit'));
    await tester.pump();

    expect(calls.map((c) => c.method), ['fastExit']);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('fast exit uses the window channel on Linux too', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('solace/window'), (
          call,
        ) async {
          calls.add(call);
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('solace/window'), null);
    });

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: FastExitButton())),
    );
    await tester.tap(find.byTooltip('Fast exit'));
    await tester.pump();

    expect(calls.map((c) => c.method), ['fastExit']);
    debugDefaultTargetPlatformOverride = null;
  });
}
