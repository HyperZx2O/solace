import 'package:flutter_test/flutter_test.dart';
import 'package:solace/config/env.dart';

void main() {
  test('valid values produce no debug problems', () {
    final env = Env.fromValues({
      Env.apiBaseUrlKey: 'https://api.example.org',
      Env.appEnvKey: 'staging',
    });
    expect(env.startupProblems(), isEmpty);
    expect(env.appEnvironment, 'staging');
  });

  test('missing API_BASE_URL is a debug blocker', () {
    final env = Env.fromValues({Env.appEnvKey: 'dev'});
    expect(env.startupProblems(), isNotEmpty);
    expect(env.startupProblems().join(), contains('API_BASE_URL'));
  });

  test('invalid app environment is a debug blocker', () {
    final env = Env.fromValues({
      Env.apiBaseUrlKey: 'https://api.example.org',
      Env.appEnvKey: 'qa',
    });
    expect(env.startupProblems().join(), contains('APP_ENV'));
  });

  test('unset optional values become null, not empty strings', () {
    final env = Env.fromValues({
      Env.apiBaseUrlKey: 'https://api.example.org',
      Env.appEnvKey: 'prod',
    });
    expect(env.updateManifestUrl, isNull);
    expect(env.resourcesVerifiedAt, isNull);
  });

  test('malformed API base URL is rejected', () {
    final env = Env.fromValues({Env.apiBaseUrlKey: '::not-a-uri'});
    expect(env.startupProblems(), isNotEmpty);
  });

  test('prod requires HTTPS', () {
    final env = Env.fromValues({
      Env.apiBaseUrlKey: 'http://api.example.org',
      Env.appEnvKey: 'prod',
    });
    expect(env.startupProblems().join(), contains('HTTPS'));
  });

  test('Google OAuth flag defaults to false', () {
    final env = Env.fromValues({
      Env.apiBaseUrlKey: 'https://api.example.org',
      Env.appEnvKey: 'prod',
    });
    expect(env.googleOAuthEnabled, isFalse);
  });

  test('Google OAuth flag can be enabled explicitly', () {
    final env = Env.fromValues({
      Env.apiBaseUrlKey: 'https://api.example.org',
      Env.appEnvKey: 'prod',
      Env.googleOAuthEnabledKey: 'true',
    });
    expect(env.googleOAuthEnabled, isTrue);
  });

  test('demo mode is rejected outside dev', () {
    final env = Env.fromValues({
      Env.apiBaseUrlKey: 'https://api.example.org',
      Env.appEnvKey: 'prod',
      Env.demoModeKey: 'true',
    });
    expect(env.startupProblems().join(), contains('DEMO_MODE'));
  });
}
