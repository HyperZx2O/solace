import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Stable Windows toast identity. The GUID/AUMID must never change after
/// release or Windows notification activation breaks.
const solaceWindowsInitializationSettings = WindowsInitializationSettings(
  appName: 'Solace',
  appUserModelId: 'com.solace.solace',
  guid: '5145a927-053d-4a4e-bb64-36f1e6ec8674',
  groupName: 'solace',
);

/// Android: asks for the runtime notification permission. Windows: registers
/// toast activation (no runtime prompt exists). Safe to call repeatedly.
Future<void> requestNotificationPermission(
  FlutterLocalNotificationsPlugin plugin,
) async {
  if (defaultTargetPlatform == TargetPlatform.windows) {
    await plugin.initialize(
      settings: const InitializationSettings(
        windows: solaceWindowsInitializationSettings,
      ),
    );
    return;
  }
  if (defaultTargetPlatform == TargetPlatform.linux) {
    // Freedesktop notifications have no runtime permission prompt.
    await plugin.initialize(
      settings: const InitializationSettings(
        linux: LinuxInitializationSettings(defaultActionName: 'Open'),
      ),
    );
    return;
  }
  if (defaultTargetPlatform != TargetPlatform.android) return;
  await plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );
  await plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.requestNotificationsPermission();
}

const String crisisChannelId = 'crisis';
const String careRemindersChannelId = 'care_reminders';
const String connectionChannelId = 'connection';

Future<void> createNotificationChannels(
  FlutterLocalNotificationsPlugin plugin,
) async {
  if (defaultTargetPlatform != TargetPlatform.android) return;
  const channels = [
    AndroidNotificationChannel(
      crisisChannelId,
      'Crisis',
      description: 'Crisis alerts and resource nudges',
      importance: Importance.high,
    ),
    AndroidNotificationChannel(
      careRemindersChannelId,
      'Care reminders',
      description: 'Daily check-in and task reminders',
      importance: Importance.defaultImportance,
    ),
    AndroidNotificationChannel(
      connectionChannelId,
      'Connection',
      description: 'Therapist connection status',
      importance: Importance.defaultImportance,
    ),
  ];
  for (final c in channels) {
    await plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(c);
  }
}
