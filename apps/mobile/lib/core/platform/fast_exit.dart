import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _windowChannel = MethodChannel('solace/window');

Future<void> fastExit() async {
  if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux) {
    try {
      await _windowChannel.invokeMethod<void>('fastExit');
      return;
    } on MissingPluginException {
      // Fall through to the framework exit path (tests / older runners).
    }
  }
  await SystemNavigator.pop();
}

class FastExitButton extends StatelessWidget {
  const FastExitButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Fast exit',
      onPressed: fastExit,
      icon: const Icon(Icons.close),
    );
  }
}
