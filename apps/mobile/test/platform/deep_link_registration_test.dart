import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android manifest registers solace auth callback scheme', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('flutter_deeplinking_enabled'));
    expect(manifest, contains('android:scheme="solace"'));
    expect(manifest, contains('android:host="auth"'));
  });

  test('Linux desktop file registers solace custom scheme', () {
    final desktop = File('linux/packaging/com.solace.solace.desktop')
        .readAsStringSync();
    expect(desktop, contains('MimeType=x-scheme-handler/solace;'));
  });
}
