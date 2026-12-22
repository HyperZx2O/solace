import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solace/auth/session.dart';
import 'package:solace/secure/token_store.dart';

/// Regression: auth requests must be JSON objects. The generated client's
/// serializer emitted key/value lists, which the API rejects with 400.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async => null,
        );
  });

  test('signup posts a JSON object body and stores tokens', () async {
    Object? captured;
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = _FakeAdapter((options) {
        if (options.path.contains('signup')) captured = options.data;
        if (options.path.contains('signup')) {
          return _json(<String, dynamic>{
            'success': true,
            'data': <String, dynamic>{
              'accessToken': 'a',
              'refreshToken': 'r',
            },
            'error': null,
          });
        }
        return _json(<String, dynamic>{
          'success': true,
          'data': <String, dynamic>{'id': 'u1', 'role': 'patient'},
          'error': null,
        });
      });
    final session = AuthSession(tokenStore: TokenStore(), dio: dio);

    final ok = await session.signup(
      'a@b.co',
      'correct-horse-12',
      ageConfirmed: true,
    );

    expect(ok, isTrue);
    expect(captured, isA<Map<String, dynamic>>());
    final body = captured as Map<String, dynamic>;
    expect(body['email'], 'a@b.co');
    expect(body['password'], 'correct-horse-12');
    expect(body['ageConfirmed'], isTrue);
  });
}

ResponseBody _json(Map<String, dynamic> body) => ResponseBody.fromString(
  jsonEncode(body),
  200,
  headers: <String, List<String>>{
    Headers.contentTypeHeader: <String>['application/json'],
  },
);

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._handler);
  final ResponseBody Function(RequestOptions) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => _handler(options);

  @override
  void close({bool force = false}) {}
}
