import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:app_links/app_links.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'app/error_screen.dart';
import 'app/providers.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'auth/session.dart';
import 'config/env.dart';
import 'core/crash_report.dart';
import 'core/logging.dart';
import 'core/platform/notification_channels.dart';
import 'core/update_notice.dart';
import 'data/local/database.dart';
import 'l10n/app_localizations.dart';
import 'sync/api_sender.dart';
import 'sync/drift_queue_store.dart';
import 'sync/queue_worker.dart';
import 'sync/sync_runtime.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final crashReports = CrashReportStore();
  FlutterError.onError = (details) {
    logError('FlutterError: ${details.exception}');
    unawaited(crashReports.record(details.exception));
    if (kDebugMode) FlutterError.presentError(details);
  };
  ErrorWidget.builder = (details) => const ErrorScreen();
  runZonedGuarded(
    () async {
      final env = Env.fromDefines();
      final problems = env.startupProblems();
      if (problems.isNotEmpty) {
        throw StateError('Missing or invalid --dart-define: $problems');
      }
      final bootstrap = ProviderContainer();
      final session = bootstrap.read(authSessionProvider);
      if (env.demoMode) session.enterDemo();

      // Same instance the router guards on; a second AuthSession from
      // this container would leave the router reading a stale role.
      final container = ProviderContainer(
        overrides: [authSessionProvider.overrideWithValue(session)],
      );
      // Create notification channels (crisis=SECRET, care_reminders, connection) up front.
      try {
        final notifPlugin = FlutterLocalNotificationsPlugin();
        await createNotificationChannels(notifPlugin);
      } catch (_) {
        // Non-Android or unsupported: no-op.
      }
      final appLinks = AppLinks();
      unawaited(() async {
        final initial = await appLinks.getInitialLink();
        if (initial != null) {
          unawaited(session.exchangeOAuthCallback(initial));
        }
        appLinks.uriLinkStream.listen((uri) {
          unawaited(session.exchangeOAuthCallback(uri));
        });
      }());

      runApp(
        UncontrolledProviderScope(
          container: container,
          child: SolaceApp(env: env, session: session),
        ),
      );

      // Deferred past the first frame: encrypted DB + sync. Never holds
      // tokens or health content in logs. The offline floor (crisis,
      // grounding) renders immediately; providers stay null until ready,
      // and a storage failure leaves them null instead of blocking UI.
      unawaited(() async {
        QueueWorker? worker;
        try {
          final database = await AppDatabase.open();
          final store = DriftSyncQueueStore(database);
          worker = QueueWorker(store: store, sender: ApiSender(session.dio));
          container.read(appDatabaseProvider.notifier).state = database;
          container.read(syncRuntimeProvider.notifier).state = SyncRuntime(
            store: store,
            worker: worker,
          );
        } catch (_) {
          logError('Database unavailable');
        }
        final connectivity = Connectivity();
        Future<void> refreshConnectivity() async {
          try {
            final results = await connectivity.checkConnectivity();
            final online = results.any((r) => r != ConnectivityResult.none);
            container.read(isOnlineProvider.notifier).state = online;
            if (online && worker != null) await worker.drain();
          } catch (_) {
            container.read(isOnlineProvider.notifier).state = false;
          }
        }

        await refreshConnectivity();
        connectivity.onConnectivityChanged.listen((results) async {
          final online = results.any((r) => r != ConnectivityResult.none);
          container.read(isOnlineProvider.notifier).state = online;
          if (online && worker != null) await worker.drain();
        });
      }());
    },
    (error, stack) {
      logError('Uncaught error: $error');
      unawaited(crashReports.record(error));
      if (kDebugMode) debugPrintStack(stackTrace: stack);
    },
  );
}

class SolaceApp extends StatefulWidget {
  const SolaceApp({super.key, required this.env, required this.session});

  final Env env;
  final AuthSession session;

  @override
  State<SolaceApp> createState() => _SolaceAppState();
}

class _SolaceAppState extends State<SolaceApp> with WidgetsBindingObserver {
  late final GoRouter _router;
  DateTime? _pausedAt;

  static const _lockAfter = Duration(seconds: 30);

  @override
  void initState() {
    super.initState();
    _router = buildRouter(widget.session, demoMode: widget.env.demoMode);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      // First backgrounding wins: `hidden` also fires on the resume path.
      _pausedAt ??= DateTime.now();
      return;
    }
    if (state != AppLifecycleState.resumed || _pausedAt == null) return;
    final away = DateTime.now().difference(_pausedAt!);
    _pausedAt = null;
    final session = widget.session;
    if (away < _lockAfter || session.isDemo || session.userId == null) return;
    final path = _router.routerDelegate.currentConfiguration.uri.path;
    const unlocked = {'/lock', '/login', '/signup', '/open', '/crisis'};
    if (!unlocked.contains(path) && !path.startsWith('/grounding/')) {
      _router.push('/lock');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildSolaceTheme(),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: _router,
      builder: (context, child) => Column(
        children: [
          UpdateNotice(env: widget.env),
          Expanded(child: child ?? const SizedBox.shrink()),
        ],
      ),
    );
  }
}
