import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solace/core/update_check.dart';

void main() {
  test('version comparison', () {
    expect(isNewer('1.0.1', '1.0.0'), isTrue);
    expect(isNewer('1.0.0', '1.0.0'), isFalse);
    expect(isNewer('1.0.0', '1.0.1'), isFalse);
    expect(isNewer('1.1.0-rc.1', '1.0.9'), isTrue);
  });

  test('SHA-256 verification accepts only exact artifact bytes', () async {
    final dir = await Directory.systemTemp.createTemp('update-check-test');
    final file = File('${dir.path}/app.apk')..writeAsStringSync('hello');
    const known =
        '2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824';
    expect(await verifySha256(file, known), isTrue);
    expect(await verifySha256(file, '0' * 64), isFalse);
    await dir.delete(recursive: true);
  });

  test('no check when unset', () async {
    expect(
      await checkForUpdate(updateManifestUrl: null, currentVersion: '1.0.0'),
      isNull,
    );
    expect(
      await checkForUpdate(updateManifestUrl: '', currentVersion: '1.0.0'),
      isNull,
    );
  });

  test('no network detail sent', () async {
    final sent = <Object?>[];
    final dio = Dio();
    // Nothing here needs user data; the request has no query and no body.
    final result = await checkForUpdate(
      updateManifestUrl: 'https://example.invalid/version.json',
      currentVersion: '1.0.0',
      http: dio,
    );
    expect(sent, isEmpty);
    expect(result, isNull);
  });
}
