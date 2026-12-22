import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

/// FD-8: check a static version manifest. No tracking is sent; only launch,
/// only if enabled by the caller, only when `updateManifestUrl` is set.
class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.url,
    required this.sha256,
  });

  final String version;
  final String url;

  /// Required lowercase/uppercase SHA-256 hex digest of the downloaded artifact.
  final String sha256;
}

/// Returns update info when the manifest version is newer and has a checksum.
Future<UpdateInfo?> checkForUpdate({
  required String? updateManifestUrl,
  required String currentVersion,
  Dio? http,
}) async {
  if (updateManifestUrl == null || updateManifestUrl.isEmpty) return null;
  try {
    final res = await (http ?? Dio()).get<dynamic>(
      updateManifestUrl,
      options: Options(receiveTimeout: const Duration(seconds: 5)),
    );
    final data = res.data;
    if (data is! Map<String, dynamic>) return null;
    final version = data['version'] as String?;
    final url = data['url'] as String?;
    final checksum = data['sha256'] as String?;
    if (version == null || url == null || checksum == null) return null;
    if (!isNewer(version, currentVersion)) return null;
    if (!RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(checksum)) return null;
    return UpdateInfo(version: version, url: url, sha256: checksum);
  } catch (_) {
    return null;
  }
}

/// Pure checksum check. No network.
Future<bool> verifySha256(File file, String expectedSha256) async {
  if (!RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(expectedSha256)) return false;
  if (!await file.exists()) return false;
  final digest = sha256.convert(await file.readAsBytes()).toString();
  return digest.toLowerCase() == expectedSha256.toLowerCase();
}

/// Downloads an artifact, verifies SHA-256, deletes it on mismatch.
Future<File?> downloadVerifiedUpdate(
  UpdateInfo info, {
  Dio? http,
  Directory? directory,
}) async {
  final targetDirectory =
      directory ?? await Directory.systemTemp.createTemp('solace-update');
  final file = File('${targetDirectory.path}/solace-${info.version}.apk');
  try {
    await (http ?? Dio()).download(info.url, file.path);
    if (await verifySha256(file, info.sha256)) return file;
  } catch (_) {}
  if (await file.exists()) await file.delete();
  return null;
}

/// Minimal dotted-version comparison. Prerelease suffixes are ignored.
bool isNewer(String candidate, String current) {
  List<int> parts(String value) => value
      .split('-')
      .first
      .split('.')
      .map((part) => int.tryParse(part) ?? 0)
      .toList();
  final a = parts(candidate);
  final b = parts(current);
  for (var i = 0; i < a.length && i < b.length; i++) {
    if (a[i] != b[i]) return a[i] > b[i];
  }
  return a.length > b.length;
}
