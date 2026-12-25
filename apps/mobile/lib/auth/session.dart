import 'package:solace_api/solace_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/build_mode.dart';
import '../config/env.dart';
import '../core/http_client.dart';
import '../data/api/auth_interceptor.dart';
import '../data/local/database.dart';
import '../secure/token_store.dart';

Future<void> launchUrlExternal(Uri uri) async {
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    throw StateError('Could not open browser');
  }
}

enum AppRole { patient, therapist, unknown }

class AuthSession extends ChangeNotifier {
  AuthSession({required this.tokenStore, required this.dio}) {
    api = AuthApi(dio, serializers);
  }

  /// Local demo account. Never hits the network.
  static const demoEmail = 'demo@solace.app';
  static const demoPassword = 'solace';

  final TokenStore tokenStore;
  final Dio dio;
  late final AuthApi api;

  AppRole role = AppRole.unknown;
  String? userId;
  String? email;
  bool expired = false;
  bool isDemo = false;

  /// Enters the placeholder app as the demo patient or therapist.
  void enterDemo({AppRole role = AppRole.patient}) {
    isDemo = true;
    expired = false;
    userId = role == AppRole.therapist ? 'demo-therapist' : 'demo-patient';
    this.role = role;
    notifyListeners();
  }

  /// Leaves demo mode without touching the server.
  void leaveDemo() {
    isDemo = false;
    expired = false;
    userId = null;
    email = null;
    role = AppRole.unknown;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    if (demoUiAllowed && email == demoEmail && password == demoPassword) {
      enterDemo();
      return true;
    }
    expired = false;
    final tokens = await _postAuth('/v1/auth/login', <String, dynamic>{
      'email': email,
      'password': password,
    });
    if (tokens != null) {
      this.email = email.trim().toLowerCase();
      await tokenStore.writeTokens(
        accessToken: tokens.$1,
        refreshToken: tokens.$2,
      );
      await _fetchRole();
      return true;
    }
    return false;
  }

  /// Posts auth JSON directly. The generated client's body serializer emits
  /// key/value lists instead of objects, which the API rejects with 400.
  Future<(String, String)?> _postAuth(
    String path,
    Map<String, dynamic> body,
  ) async {
    final res = await dio.post<dynamic>(path, data: body);
    final data = (res.data as Map<String, dynamic>?)?['data'];
    if (data is! Map<String, dynamic>) return null;
    final access = data['accessToken'];
    final refresh = data['refreshToken'];
    if (access is! String || refresh is! String) return null;
    return (access, refresh);
  }

  Future<bool> signup(
    String email,
    String password, {
    required bool ageConfirmed,
    String role = 'patient',
  }) async {
    expired = false;
    final tokens = await _postAuth('/v1/auth/signup', <String, dynamic>{
      'email': email,
      'password': password,
      'ageConfirmed': ageConfirmed,
      'role': role,
    });
    if (tokens != null) {
      this.email = email.trim().toLowerCase();
      await tokenStore.writeTokens(
        accessToken: tokens.$1,
        refreshToken: tokens.$2,
      );
      await _fetchRole();
      return true;
    }
    return false;
  }

  Future<void> _fetchRole() async {
    try {
      // Direct GET: the generated client's envelope parsing drops the role.
      final res = await dio.get<dynamic>('/v1/auth/me');
      final data = (res.data as Map<String, dynamic>?)?['data'];
      if (data is Map<String, dynamic>) {
        userId = data['id'] as String?;
        final roleName = data['role'];
        role = (roleName == 'therapist' || roleName == 'safety_team')
            ? AppRole.therapist
            : AppRole.patient;
      }
    } catch (_) {
      role = AppRole.unknown;
    }
    notifyListeners();
  }

  Future<bool> requestPasswordReset(String email) async {
    try {
      await dio.post<dynamic>(
        '/v1/auth/forgot-password',
        data: <String, dynamic>{'email': email.trim().toLowerCase()},
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> startGoogleOAuth({required String role}) async {
    final start = Uri.parse(dio.options.baseUrl)
        .replace(path: '/v1/auth/oauth/google/start')
        .replace(queryParameters: <String, String>{'role': role});
    await launchUrlExternal(start);
  }

  Future<bool> exchangeOAuthCode(String code) async {
    final tokens = await _postAuth('/v1/auth/oauth/exchange', <String, dynamic>{
      'code': code,
    });
    if (tokens == null) return false;
    await tokenStore.writeTokens(
      accessToken: tokens.$1,
      refreshToken: tokens.$2,
    );
    await _fetchRole();
    return true;
  }

  Future<bool> exchangeOAuthCallback(Uri uri) async {
    if (uri.scheme != 'solace' || uri.host != 'auth') return false;
    if (uri.path != '/callback') return false;
    final error = uri.queryParameters['error'];
    if (error != null && error.isNotEmpty) return false;
    final code = uri.queryParameters['code'];
    if (code == null || code.isEmpty) return false;
    return exchangeOAuthCode(code);
  }

  Future<bool> resetPassword(String token, String newPassword) async {
    try {
      await dio.post<dynamic>(
        '/v1/auth/reset-password',
        data: <String, dynamic>{'token': token, 'newPassword': newPassword},
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout({AppDatabase? database}) async {
    try {
      await api.logout();
    } catch (_) {}
    await tokenStore.clear();
    await database?.deleteFile();
    role = AppRole.unknown;
    userId = null;
    email = null;
    expired = false;
    isDemo = false;
    notifyListeners();
  }
}

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

final authSessionProvider = Provider<AuthSession>((ref) {
  final store = ref.watch(tokenStoreProvider);
  final dio = HttpClient(Env.fromDefines()).create();
  final session = AuthSession(tokenStore: store, dio: dio);
  final interceptor = AuthInterceptor(
    tokenStore: store,
    refresh: (rt) async {
      final res = await dio.post<dynamic>(
        '/v1/auth/refresh',
        data: <String, dynamic>{'refreshToken': rt},
      );
      final data = (res.data as Map<String, dynamic>?)?['data'];
      final access = data is Map<String, dynamic> ? data['accessToken'] : null;
      return access is String ? access : null;
    },
    onSessionExpired: () {
      // Demo sessions hold no real tokens; a 401 from sync attempts must
      // not expire the demo flow into /login.
      if (session.isDemo) return;
      session.expired = true;
      store.clear();
    },
  );
  dio.interceptors.add(interceptor);
  return session;
});
