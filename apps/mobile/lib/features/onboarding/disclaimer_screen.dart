import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design/tokens.g.dart';
import '../../design/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import 'onboarding_analytics.dart';
import 'onboarding_scaffold.dart';
import 'onboarding_state.dart';

class DisclaimerScreen extends ConsumerStatefulWidget {
  const DisclaimerScreen({super.key});

  @override
  ConsumerState<DisclaimerScreen> createState() => _DisclaimerScreenState();
}

class _DisclaimerScreenState extends ConsumerState<DisclaimerScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(onboardingProvider.notifier).restore();
    ref.read(onboardingAnalyticsProvider).stepCompleted('disclaimer');
  }

  Future<void> _continue() async {
    final current = ref.read(onboardingProvider);
    if (!current.disclaimerAck) {
      setState(() {});
      return;
    }
    await ref
        .read(onboardingProvider.notifier)
        .update(current.copyWith(step: 3));
    if (!mounted) return;
    context.push('/onboarding/consent');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(onboardingProvider);
    if (!state.ready) {
      return Scaffold(
        backgroundColor: hero_base,
        body: Center(child: busyLabel(context, l10n.commonLoading)),
      );
    }
    return OnboardingScaffold(
      title: l10n.disclaimerTitle,
      onBack: () =>
          context.canPop() ? context.pop() : context.go('/onboarding/account'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          Text(
            l10n.disclaimerTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text(l10n.disclaimerIntro),
          const SizedBox(height: 12),
          Text(l10n.disclaimerScores),
          const SizedBox(height: 12),
          Text(l10n.disclaimerCrisis),
          const SizedBox(height: 8),
          AccentLink(
            label: l10n.welcomeCrisisLink,
            onPressed: () => context.push('/crisis'),
          ),
          const SizedBox(height: 12),
          Text(l10n.disclaimerDoctor),
          const SizedBox(height: 24),
          Semantics(
            checked: state.disclaimerAck,
            child: CheckboxListTile(
              value: state.disclaimerAck,
              onChanged: (value) async {
                await ref
                    .read(onboardingProvider.notifier)
                    .update(
                      ref
                          .read(onboardingProvider)
                          .copyWith(
                            disclaimerAck: value ?? false,
                            disclaimerAckAt: (value ?? false)
                                ? DateTime.now()
                                : ref.read(onboardingProvider).disclaimerAckAt,
                          ),
                    );
              },
              title: Text(l10n.disclaimerUnderstand),
            ),
          ),
          if (!state.disclaimerAck)
            Text(
              l10n.disclaimerAckRequired,
              style: const TextStyle(color: bot_clay),
            ),
          const SizedBox(height: 20),
          PrimaryPill(
            label: l10n.disclaimerUnderstand,
            onPressed: state.disclaimerAck ? _continue : null,
          ),
        ],
      ),
    );
  }
}
