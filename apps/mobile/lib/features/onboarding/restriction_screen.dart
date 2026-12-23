import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design/tokens.g.dart';
import '../../design/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import 'onboarding_scaffold.dart';
import 'onboarding_state.dart';

class RestrictionScreen extends ConsumerStatefulWidget {
  const RestrictionScreen({super.key});

  @override
  ConsumerState<RestrictionScreen> createState() => _RestrictionScreenState();
}

class _RestrictionScreenState extends ConsumerState<RestrictionScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(onboardingProvider.notifier).restore();
  }

  Future<void> _continue() async {
    final current = ref.read(onboardingProvider);
    if (!current.restrictionAck) {
      setState(() {});
      return;
    }
    await ref
        .read(onboardingProvider.notifier)
        .update(current.copyWith(step: 5));
    if (!mounted) return;
    context.push('/onboarding/survey');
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
      title: l10n.restrictionTitle,
      onBack: () =>
          context.canPop() ? context.pop() : context.go('/onboarding/consent'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          Text(
            l10n.restrictionTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text(l10n.restrictionBody),
          const SizedBox(height: 12),
          Text(l10n.restrictionLevels),
          const SizedBox(height: 20),
          Text(
            l10n.restrictionNeverRestricted,
            style: const TextStyle(color: bot_leaf),
          ),
          const SizedBox(height: 24),
          Semantics(
            checked: state.restrictionAck,
            child: CheckboxListTile(
              value: state.restrictionAck,
              onChanged: (value) async {
                await ref
                    .read(onboardingProvider.notifier)
                    .update(
                      ref
                          .read(onboardingProvider)
                          .copyWith(restrictionAck: value ?? false),
                    );
              },
              title: Text(l10n.restrictionUnderstand),
            ),
          ),
          if (!state.restrictionAck)
            Text(
              l10n.restrictionAckRequired,
              style: const TextStyle(color: bot_clay),
            ),
          const SizedBox(height: 20),
          PrimaryPill(
            label: l10n.restrictionUnderstand,
            onPressed: state.restrictionAck ? _continue : null,
          ),
        ],
      ),
    );
  }
}
