import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:solace_api/solace_api.dart';

import '../../app/providers.dart';
import '../../auth/session.dart';
import '../../design/tokens.g.dart';
import '../../design/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import 'onboarding_analytics.dart';
import 'onboarding_scaffold.dart';
import 'onboarding_state.dart';

class TherapistPromptScreen extends ConsumerStatefulWidget {
  const TherapistPromptScreen({super.key});

  @override
  ConsumerState<TherapistPromptScreen> createState() =>
      _TherapistPromptScreenState();
}

class _TherapistPromptScreenState extends ConsumerState<TherapistPromptScreen> {
  final _value = TextEditingController();
  TherapistMode _mode = TherapistMode.email;
  bool _busy = false;
  String? _error;
  bool _savedLocally = false;

  @override
  void initState() {
    super.initState();
    ref.read(onboardingProvider.notifier).restore();
    ref.read(onboardingAnalyticsProvider).stepCompleted('therapist');
  }

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  Future<void> _save(TherapistMode mode) async {
    final current = ref.read(onboardingProvider);
    await ref
        .read(onboardingProvider.notifier)
        .update(
          current.copyWith(
            therapistMode: mode,
            therapistValue: mode == TherapistMode.none
                ? ''
                : _value.text.trim(),
            onboardingCompletedAt:
                current.onboardingCompletedAt ?? DateTime.now().toUtc(),
            step: 9,
          ),
        );
    if (!mounted) return;
    context.go('/home');
  }

  Future<void> _later() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: hero_base,
        title: Text(l10n.therapistLaterTitle),
        content: Text(l10n.therapistLaterBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonBack),
          ),
          PrimaryPill(
            label: l10n.therapistLater,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true) await _save(TherapistMode.none);
  }

  Future<void> _connect(TherapistMode mode) async {
    final l10n = AppLocalizations.of(context);
    final value = _value.text.trim();
    if (value.isEmpty) {
      setState(() => _error = l10n.errorValidationFailed);
      return;
    }
    if (!ref.read(isOnlineProvider)) {
      // Offline: save the request; nothing is claimed as connected.
      await ref
          .read(onboardingProvider.notifier)
          .update(
            ref
                .read(onboardingProvider)
                .copyWith(therapistMode: mode, therapistValue: value),
          );
      if (!mounted) return;
      setState(() => _savedLocally = true);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final session = ref.read(authSessionProvider);
      if (session.isDemo) {
        await _save(mode);
        return;
      }
      if (mode == TherapistMode.email) {
        final state = ref.read(onboardingProvider);
        final res = await session.dio.post<dynamic>(
          '/v1/patient/invites',
          data: <String, dynamic>{
            'therapistEmail': value,
            'patientFirstName': state.firstName.trim().isEmpty
                ? 'Patient'
                : state.firstName.trim(),
          },
        );
        final data = (res.data as Map<String, dynamic>)['data'];
        final token = data is Map<String, dynamic>
            ? data['token'] as String?
            : null;
        if (!mounted) return;
        if (token != null && token.isNotEmpty) {
          await showDialog<void>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              backgroundColor: hero_base,
              title: const Text('Share this invite code with your therapist'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your therapist enters this code in their app. You will still confirm the connection before anything is shared.',
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    token,
                    style: Theme.of(dialogContext).textTheme.titleMedium,
                  ),
                ],
              ),
              actions: [
                PrimaryPill(
                  label: l10n.commonContinue,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
              ],
            ),
          );
          if (!mounted) return;
        }
        await _save(mode);
        return;
      }
      final api = InvitesAndConnectionsApi(session.dio, serializers);
      await api.connectByCode(
        connectByCodeRequest: ConnectByCodeRequest((b) => b..code = value),
      );
      await _save(mode);
    } catch (_) {
      if (!mounted) return;
      // Never echo the server message: it may contain identifiers.
      setState(() {
        _error = l10n.therapistError;
        _savedLocally = true;
      });
      await ref
          .read(onboardingProvider.notifier)
          .update(
            ref
                .read(onboardingProvider)
                .copyWith(therapistMode: mode, therapistValue: value),
          );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mode = _mode;
    return OnboardingScaffold(
      title: l10n.therapistPromptTitle,
      onBack: () =>
          context.canPop() ? context.pop() : context.go('/onboarding/prefs'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.therapistPrompt),
          const SizedBox(height: 12),
          Text(
            l10n.therapistDataNote,
            style: const TextStyle(color: body_muted),
          ),
          const SizedBox(height: 16),
          RadioGroup<TherapistMode>(
            groupValue: mode,
            onChanged: (value) => setState(() {
              if (value == null) return;
              _mode = value;
              _value.clear();
              _savedLocally = false;
              _error = null;
            }),
            child: Column(
              children: <Widget>[
                for (final option in TherapistMode.values)
                  if (option != TherapistMode.none)
                    ListTile(
                      leading: Radio<TherapistMode>(value: option),
                      title: Text(
                        option == TherapistMode.email
                            ? l10n.therapistEmail
                            : l10n.therapistCode,
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _value,
            keyboardType: mode == TherapistMode.email
                ? TextInputType.emailAddress
                : TextInputType.text,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: mode == TherapistMode.email
                  ? l10n.therapistEmail
                  : l10n.therapistCode,
              hintText: mode == TherapistMode.email
                  ? l10n.therapistEmailHint
                  : l10n.therapistCodeHint,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            mode == TherapistMode.email
                ? l10n.therapistEmailNote
                : l10n.therapistCodeNote,
            style: const TextStyle(color: body_muted),
          ),
          if (_savedLocally) ...[
            const SizedBox(height: 8),
            Text(
              l10n.therapistConnectedPending,
              style: const TextStyle(color: bot_leaf),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(_error!, style: const TextStyle(color: bot_clay)),
            ),
          ],
          const SizedBox(height: 24),
          PrimaryPill(
            label: _busy ? l10n.commonLoading : l10n.therapistConnect,
            onPressed: _busy ? null : () => _connect(mode),
          ),
          const SizedBox(height: 12),
          OutlinePill(label: l10n.therapistLater, onPressed: _later),
          const SizedBox(height: 12),
          AccentLink(
            label: l10n.welcomeHelpNow,
            onPressed: () => postponeAndOpenGrounding(context, ref),
          ),
        ],
      ),
    );
  }
}
