import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design/tokens.g.dart';
import '../../design/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import 'onboarding_analytics.dart';
import 'onboarding_scaffold.dart';
import 'onboarding_state.dart';
import 'survey/survey_content.dart';
import 'survey/survey_scoring.dart';

class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen({super.key});

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  final _firstName = TextEditingController();

  @override
  void initState() {
    super.initState();
    ref.read(onboardingProvider.notifier).restore();
    ref.read(onboardingAnalyticsProvider).stepCompleted('results');
  }

  @override
  void dispose() {
    _firstName.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final current = ref.read(onboardingProvider);
    await ref
        .read(onboardingProvider.notifier)
        .update(current.copyWith(firstName: _firstName.text.trim(), step: 7));
    if (!mounted) return;
    context.push('/onboarding/prefs');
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
    final scores = <SurveyScore>[];
    for (final block in onboardingBlocks) {
      scores.add(scoreSurvey(block, state.answersFor(block)));
    }
    final phq9 = scores.first;
    // Computed and stored, never shown: stageFor and scores stay out of copy.
    stageFor(scores);
    final restriction = restrictionFor(
      phq9,
      therapistConnected: state.therapistMode != TherapistMode.none,
    );

    return OnboardingScaffold(
      title: l10n.resultsTitle,
      onBack: () =>
          context.canPop() ? context.pop() : context.go('/onboarding/survey'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          TextField(
            controller: _firstName,
            decoration: InputDecoration(labelText: l10n.resultsFirstName),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 24),
          Text(
            l10n.resultsSummary,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text(l10n.resultsSummaryBody),
          const SizedBox(height: 20),
          Text(
            l10n.resultsProvisionalStage,
            style: const TextStyle(color: bot_leaf),
          ),
          const SizedBox(height: 8),
          Text(
            restriction == RestrictionDecision.none
                ? l10n.resultsRestrictionNone
                : l10n.resultsRestrictionRestricted,
          ),
          const SizedBox(height: 12),
          Text(l10n.resultsDisclaimer),
          if (!phq9.complete) ...[
            const SizedBox(height: 16),
            Text(
              l10n.surveyPartialTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(l10n.surveyPartialNext),
          ],
          const SizedBox(height: 32),
          PrimaryPill(label: l10n.commonContinue, onPressed: _continue),
        ],
      ),
    );
  }
}
