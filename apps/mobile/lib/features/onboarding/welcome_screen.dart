import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design/motion/motion.dart';
import '../../design/tokens.g.dart';
import '../../design/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import 'onboarding_scaffold.dart';
import 'onboarding_state.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(onboardingProvider.notifier).restore();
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
      title: l10n.appTitle,
      child: Reveal(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Text(
              l10n.welcomeNotTherapy,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Text(l10n.welcomeIntro),
            const SizedBox(height: 24),
            Text(
              l10n.welcomeCrisisLink,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            AccentLink(
              label: l10n.welcomeCrisisLink,
              onPressed: () => context.push('/crisis'),
            ),
            AccentLink(
              label: l10n.welcomeGroundingLink,
              onPressed: () => context.push('/grounding/box'),
            ),
            if (state.hasProgress) ...[
              const SizedBox(height: 20),
              Card(
                color: glass_fill,
                child: Padding(
                  padding: const EdgeInsets.all(gutter),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.welcomeResumeTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(l10n.welcomeResumeBody),
                      const SizedBox(height: 10),
                      PrimaryPill(
                        label: l10n.welcomeResumeAction,
                        onPressed: () => context.go(_resumeRoute(state)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 32),
            PrimaryPill(
              label: l10n.welcomeContinue,
              onPressed: () => context.push('/onboarding/account'),
            ),
            const SizedBox(height: 12),
            OutlinePill(
              label: l10n.welcomeHelpNow,
              onPressed: () => postponeAndOpenGrounding(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

String _resumeRoute(OnboardingState state) {
  if (state.step >= 8) return '/onboarding/therapist';
  if (state.step >= 7) return '/onboarding/prefs';
  if (state.step >= 6) return '/onboarding/results';
  if (state.step >= 5) return '/onboarding/survey';
  if (state.step >= 4) return '/onboarding/restriction';
  if (state.step >= 3) return '/onboarding/consent';
  if (state.step >= 2) return '/onboarding/disclaimer';
  if (state.step >= 1) return '/onboarding/account';
  return '/onboarding/welcome';
}
