import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../auth/session.dart';
import '../../design/tokens.g.dart';
import '../../design/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import 'onboarding_scaffold.dart';
import 'onboarding_state.dart';

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

bool validEmail(String value) => _emailPattern.hasMatch(value.trim());

bool validPassword(String value) =>
    value.length >= 12 &&
    value.contains(RegExp(r'[A-Za-z]')) &&
    value.contains(RegExp(r'[0-9]'));

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _adult = false;
  bool _busy = false;
  bool _loginMode = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    ref.read(onboardingProvider.notifier).restore();
    // Already signed up via the standalone auth screen (/signup): this
    // wizard step would only duplicate account creation, so skip it.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (ref.read(authSessionProvider).userId != null) {
        await ref
            .read(onboardingProvider.notifier)
            .update(ref.read(onboardingProvider).copyWith(step: 2));
        if (!mounted) return;
        context.push('/onboarding/disclaimer');
      }
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final emailOk = validEmail(_email.text);
    final passwordOk = validPassword(_password.text);
    if (_loginMode) {
      // Returning user on the same page: no 18+ gate, no complexity rules.
      if (!emailOk || _password.text.isEmpty) {
        setState(() {});
        return;
      }
      if (!ref.read(isOnlineProvider)) {
        setState(() => _error = l10n.commonOfflineNotice);
        return;
      }
      setState(() {
        _busy = true;
        _error = null;
      });
      try {
        final ok = await ref
            .read(authSessionProvider)
            .login(_email.text.trim(), _password.text);
        if (!mounted) return;
        if (!ok) {
          setState(
            () => _error = 'Could not log in. Check your email and password.',
          );
          return;
        }
        context.go('/home');
      } catch (_) {
        if (!mounted) return;
        setState(
          () => _error = 'Could not log in. Check your email and password.',
        );
      } finally {
        if (mounted) setState(() => _busy = false);
      }
      return;
    }
    if (!_adult) {
      // Hard stop. No account and no consent record are created.
      await ref
          .read(onboardingProvider.notifier)
          .update(
            ref.read(onboardingProvider).copyWith(under18: true, step: 1),
          );
      if (!mounted) return;
      context.push('/onboarding/under18');
      return;
    }
    // Already signed up via the auth screen on this entry path: the account
    // exists, so advance instead of creating a duplicate (server 409).
    // Before field validation: the pre-filled session needs no re-entry.
    if (ref.read(authSessionProvider).userId != null) {
      await ref
          .read(onboardingProvider.notifier)
          .update(ref.read(onboardingProvider).copyWith(step: 2));
      if (!mounted) return;
      context.push('/onboarding/disclaimer');
      return;
    }
    if (!emailOk || !passwordOk) {
      setState(() {});
      return;
    }
    if (!ref.read(isOnlineProvider)) {
      setState(() => _error = l10n.commonOfflineNotice);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final ok = await ref
          .read(authSessionProvider)
          .signup(_email.text.trim(), _password.text, ageConfirmed: true);
      if (!mounted) return;
      if (!ok) {
        setState(() => _error = l10n.accountError);
        return;
      }
      await ref
          .read(onboardingProvider.notifier)
          .update(ref.read(onboardingProvider).copyWith(step: 2));
      if (!mounted) return;
      context.push('/onboarding/disclaimer');
    } catch (_) {
      if (!mounted) return;
      // Never echo a server error that could carry personal data.
      setState(() => _error = l10n.accountError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final online = ref.watch(isOnlineProvider);
    final emailError = _email.text.isEmpty || validEmail(_email.text)
        ? null
        : l10n.accountEmailError;
    final passwordError =
        _loginMode || _password.text.isEmpty || validPassword(_password.text)
        ? null
        : l10n.accountPasswordError;

    return OnboardingScaffold(
      title: l10n.accountTitle,
      onBack: () =>
          context.canPop() ? context.pop() : context.go('/onboarding/welcome'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: l10n.accountEmail,
              errorText: emailError,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: InputDecoration(
              labelText: l10n.accountPassword,
              errorText: passwordError,
              helperText: l10n.accountPasswordHint,
              helperMaxLines: 3,
            ),
          ),
          const SizedBox(height: 12),
          if (!_loginMode)
            Semantics(
              checked: _adult,
              child: CheckboxListTile(
                value: _adult,
                onChanged: (value) => setState(() => _adult = value ?? false),
                title: Text(l10n.accountAgeConfirm),
                subtitle: _adult
                    ? null
                    : Text(
                        l10n.accountAgeError,
                        style: const TextStyle(color: bot_clay),
                      ),
              ),
            ),
          if (!online) ...[const SizedBox(height: 8), offlineNotice(context)],
          if (_error != null) ...[
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(_error!, style: const TextStyle(color: bot_clay)),
            ),
          ],
          const SizedBox(height: 20),
          PrimaryPill(
            label: _busy
                ? (_loginMode ? 'Logging in…' : l10n.accountBusy)
                : (_loginMode ? 'Log in' : l10n.accountCreate),
            onPressed: _busy ? null : _submit,
          ),
          const SizedBox(height: 12),
          AccentLink(
            label: _loginMode ? 'Create account instead' : 'Log in instead',
            onPressed: () => setState(() {
              _loginMode = !_loginMode;
              _error = null;
            }),
          ),
          const SizedBox(height: 12),
          if (!_adult && !_loginMode)
            Text(
              l10n.accountAgeUnder18,
              style: const TextStyle(color: body_muted),
            ),
        ],
      ),
    );
  }
}
