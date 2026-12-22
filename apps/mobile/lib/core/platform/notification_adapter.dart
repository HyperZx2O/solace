import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../platform/notification_channels.dart';

abstract class NotificationAdapter {
  Future<void> show({
    required String channelId,
    required String title,
    required String body,
  });
  Future<void> createChannels();
}

class LocalNotificationAdapter implements NotificationAdapter {
  LocalNotificationAdapter(this._plugin);
  final FlutterLocalNotificationsPlugin _plugin;

  @override
  Future<void> createChannels() => createNotificationChannels(_plugin);

  @override
  Future<void> show({
    required String channelId,
    required String title,
    required String body,
  }) async {
    final visibility = channelId == crisisChannelId
        ? NotificationVisibility.secret
        : NotificationVisibility.private;
    if (defaultTargetPlatform == TargetPlatform.windows) {
      await _plugin.initialize(
        settings: const InitializationSettings(
          windows: solaceWindowsInitializationSettings,
        ),
      );
    } else if (defaultTargetPlatform == TargetPlatform.linux) {
      await _plugin.initialize(
        settings: const InitializationSettings(
          linux: LinuxInitializationSettings(defaultActionName: 'Open'),
        ),
      );
    }
    await _plugin.show(
      id: channelId.hashCode,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelId,
          visibility: visibility,
        ),
        windows: const WindowsNotificationDetails(),
        linux: const LinuxNotificationDetails(),
      ),
    );
  }
}

class FakeNotificationAdapter implements NotificationAdapter {
  final List<Map<String, String>> shown = [];
  @override
  Future<void> createChannels() async {}
  @override
  Future<void> show({
    required String channelId,
    required String title,
    required String body,
  }) async {
    shown.add({'channelId': channelId, 'title': title, 'body': body});
  }
}
