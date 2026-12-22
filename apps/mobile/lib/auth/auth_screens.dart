import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/desktop_shell.dart';
import '../auth/session.dart';
import '../config/env.dart';
import '../config/build_mode.dart';
import '../core/platform/notification_channels.dart';
import '../core/validators.dart';
import '../design/motion/motion.dart';
import '../design/tokens.g.dart';
import '../design/widgets/buttons.dart';
import '../l10n/app_localizations.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final email = _email.text.trim();
    if (!Validators.isValidEmail(email)) {
      setState(() => _error = l10n.accountEmailError);
      return;
    }
    if (_password.text.isEmpty) {
      setState(() => _error = l10n.errorValidationFailed);
      return;
    }
    final session = ref.read(authSessionProvider);
    final isDemoCreds =
        demoUiAllowed &&
        email == AuthSession.demoEmail &&
        _password.text == AuthSession.demoPassword;
    if (!isDemoCreds && session.dio.options.baseUrl.isEmpty) {
      setState(() => _error = l10n.errorDependencyUnavailable);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final ok = await session.login(email, _password.text);
      if (!mounted) return;
      if (ok) {
        unawaited(
          requestNotificationPermission(FlutterLocalNotificationsPlugin()),
        );
        context.go(session.role == AppRole.therapist ? '/t/pending' : '/home');
      } else {
        setState(() => _error = l10n.errorUnauthenticated);
      }
    } catch (_) {
      if (mounted) setState(() => _error = l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _demo() {
    ref.read(authSessionProvider).enterDemo();
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(gutter),
          child: DesktopMeasure(
            maxWidth: 480,
            child: Reveal(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Log in',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _email,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _password,
                    decoration: const InputDecoration(labelText: 'Password'),
                    obscureText: true,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: const TextStyle(color: bot_clay)),
                  ],
                  const SizedBox(height: 16),
                  PrimaryPill(
                    label: _busy ? 'Logging in…' : 'Log in',
                    onPressed: _busy ? null : _submit,
                  ),
                  const SizedBox(height: 8),
                  if (Env.fromDefines().googleOAuthEnabled) ...[
                    OutlinePill(
                      label: 'Continue with Google',
                      icon: Icons.g_mobiledata,
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        try {
                          await ref
                              .read(authSessionProvider)
                              .startGoogleOAuth(role: 'patient');
                        } catch (_) {
                          if (!mounted) return;
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Could not open Google sign-in.'),
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
                  AccentLink(
                    label: 'Forgot password?',
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final ok = await ref
                          .read(authSessionProvider)
                          .requestPasswordReset(_email.text);
                      if (!mounted) return;
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'If that account exists, reset instructions were sent.'
                                : 'Could not request a reset. Try again.',
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  AccentLink(
                    label: 'Create account',
                    onPressed: () => context.push('/signup'),
                  ),
                  const Spacer(),
                  if (demoUiAllowed) ...[
                    Text(
                      'Demo account\n${AuthSession.demoEmail}\nPassword: ${AuthSession.demoPassword}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall!,
                    ),
                    const SizedBox(height: 10),
                    OutlinePill(
                      label: 'Continue with demo account',
                      onPressed: _demo,
                    ),
                    const SizedBox(height: 4),
                  ],
                  AccentLink(
                    label: 'Back to start',
                    onPressed: () => context.go('/open'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key, this.initialRole = 'patient'});

  final String initialRole;

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _adult = false;
  bool _busy = false;
  late String _role;
  String? _error;

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole == 'therapist' ? 'therapist' : 'patient';
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final email = _email.text.trim();
    if (!Validators.isValidEmail(email)) {
      setState(() => _error = l10n.accountEmailError);
      return;
    }
    if (!Validators.isValidPassword(_password.text)) {
      setState(() => _error = l10n.accountPasswordError);
      return;
    }
    if (!_adult) {
      setState(() => _error = l10n.accountAgeError);
      return;
    }
    final session = ref.read(authSessionProvider);
    if (session.dio.options.baseUrl.isEmpty) {
      setState(() => _error = l10n.accountError);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final ok = await session.signup(
        email,
        _password.text,
        ageConfirmed: true,
        role: _role,
      );
      if (!mounted) return;
      if (ok) {
        unawaited(
          requestNotificationPermission(FlutterLocalNotificationsPlugin()),
        );
        context.go(
          session.role == AppRole.therapist
              ? '/t/welcome'
              : '/onboarding/welcome',
        );
      } else {
        setState(() => _error = l10n.accountError);
      }
    } catch (_) {
      if (mounted) setState(() => _error = l10n.accountError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _demo() {
    final role = _role == 'therapist' ? AppRole.therapist : AppRole.patient;
    ref.read(authSessionProvider).enterDemo(role: role);
    context.go(
      role == AppRole.therapist ? '/t/welcome' : '/onboarding/welcome',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(gutter),
          child: DesktopMeasure(
            maxWidth: 480,
            child: Reveal(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Create account',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _email,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _password,
                    decoration: const InputDecoration(labelText: 'Password'),
                    obscureText: true,
                  ),
                  const SizedBox(height: 8),
                  const SizedBox(height: 8),
                  Text(
                    _role == 'therapist'
                        ? 'Therapist account'
                        : 'Patient account',
                    style: const TextStyle(color: body_muted),
                  ),
                  const SizedBox(height: 4),
                  CheckboxListTile(
                    value: _adult,
                    onChanged: (value) =>
                        setState(() => _adult = value ?? false),
                    title: Text(AppLocalizations.of(context).accountAgeConfirm),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: const TextStyle(color: bot_clay)),
                  ],
                  const SizedBox(height: 16),
                  PrimaryPill(
                    label: _busy ? 'Creating…' : 'Sign up',
                    onPressed: _busy ? null : _submit,
                  ),
                  const Spacer(),
                  if (Env.fromDefines().googleOAuthEnabled) ...[
                    OutlinePill(
                      label: 'Continue with Google',
                      icon: Icons.g_mobiledata,
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        try {
                          await ref
                              .read(authSessionProvider)
                              .startGoogleOAuth(role: _role);
                        } catch (_) {
                          if (!mounted) return;
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Could not open Google sign-in.'),
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (demoUiAllowed)
                    OutlinePill(label: 'Create demo account', onPressed: _demo),
                  const SizedBox(height: 4),
                  AccentLink(
                    label: 'Back to start',
                    onPressed: () => context.go('/open'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
