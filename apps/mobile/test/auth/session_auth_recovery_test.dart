import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solace/auth/session.dart';
import 'package:solace/secure/token_store.dart';

ResponseBody _json(Map<String, dynamic> body, [int status = 200]) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );

class _FakeAdapter implements HttpClientAdapter {
  final responses = <RequestOptions, ResponseBody>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/v1/auth/forgot-password') {
      return _json(<String, dynamic>{'success': true, 'data': null});
    }
    if (options.path == '/v1/auth/reset-password') {
      final body = options.data as Map<String, dynamic>?;
      return body?['token'] == 'valid-token'
          ? _json(<String, dynamic>{'success': true, 'data': null})
          : _json(<String, dynamic>{'success': false}, 401);
    }
    if (options.path == '/v1/auth/me') {
      return _json(<String, dynamic>{
        'success': true,
        'data': <String, dynamic>{
          'id': '1',
          'role': 'patient',
          'status': 'active',
        },
      });
    }
    if (options.path == '/v1/auth/oauth/exchange') {
      return _json(<String, dynamic>{
        'success': true,
        'data': <String, dynamic>{
          'accessToken': 'access',
          'refreshToken': 'refresh',
        },
      });
    }
    return ResponseBody.fromString('{"success":false}', 404);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
        (call) async => null,
      );
  AuthSession session() {
    final dio = Dio()..httpClientAdapter = _FakeAdapter();
    dio.options.baseUrl = 'https://api.example.org';
    return AuthSession(tokenStore: TokenStore(), dio: dio);
  }

  test('password reset request succeeds generically', () async {
    expect(await session().requestPasswordReset('a@b.com'), isTrue);
  });

  test('valid reset token calls reset endpoint', () async {
    expect(await session().resetPassword('valid-token', 'password123'), isTrue);
  });

  test('callback accepts one-time OAuth code', () async {
    final s = session();
    expect(
      await s.exchangeOAuthCallback(
        Uri.parse('solace://auth/callback?code=one'),
      ),
      isTrue,
    );
  });

  test('callback rejects errors and malformed links', () async {
    final s = session();
    expect(
      await s.exchangeOAuthCallback(
        Uri.parse('solace://auth/callback?error=denied'),
      ),
      isFalse,
    );
    expect(
      await s.exchangeOAuthCallback(Uri.parse('https://example.org/cb')),
      isFalse,
    );
  });
}
