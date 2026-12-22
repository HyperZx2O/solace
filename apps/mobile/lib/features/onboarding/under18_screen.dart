import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../design/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import 'onboarding_scaffold.dart';

/// Hard stop. No account, no consent record, no survey can be created here.
class Under18Screen extends StatelessWidget {
  const Under18Screen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OnboardingScaffold(
      title: l10n.under18Title,
      onBack: () =>
          context.canPop() ? context.pop() : context.go('/onboarding/welcome'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          Text(
            l10n.under18Title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text(l10n.under18Body),
          const SizedBox(height: 24),
          Text(
            l10n.under18Resources,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(l10n.under18Crisis),
          const SizedBox(height: 12),
          PrimaryPill(
            label: l10n.under18Crisis,
            onPressed: () => context.push('/crisis'),
          ),
          const SizedBox(height: 12),
          Text(l10n.under18Grounding),
          const SizedBox(height: 12),
          OutlinePill(
            label: l10n.commonGrounding,
            onPressed: () => context.push('/grounding/box'),
          ),
          const SizedBox(height: 24),
          AccentLink(
            label: l10n.under18Back,
            onPressed: () => context.go('/onboarding/welcome'),
          ),
        ],
      ),
    );
  }
}
