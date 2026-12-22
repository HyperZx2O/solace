import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solace/features/onboarding/onboarding_state.dart';
import 'package:solace/features/onboarding/results_screen.dart';
import 'package:solace/features/onboarding/survey/survey_content.dart';
import 'package:solace/features/onboarding/survey/survey_scoring.dart';
import 'package:solace/l10n/app_localizations.dart';
import 'package:solace/l10n/app_localizations_en.dart';

import '../onboarding/fakes.dart';

ProviderContainer _container([OnboardingState? state]) => ProviderContainer(
  overrides: [
    onboardingPersistenceProvider.overrideWithValue(
      MemoryOnboardingPersistence(state),
    ),
  ],
);

void main() {
  test(
    'full onboarding state path completes through therapist choice',
    () async {
      final container = _container(readyState);
      final notifier = container.read(onboardingProvider.notifier);

      await notifier.update(
        container
            .read(onboardingProvider)
            .copyWith(
              consents: <String, bool>{
                'crisis_detection': true,
                'tier3_therapist_alert': true,
                'journal_storage': true,
              },
              step: 3,
            ),
      );
      await notifier.update(
        container
            .read(onboardingProvider)
            .copyWith(step: 4, restrictionAck: true),
      );
      final phq9 = onboardingBlocks.first;
      for (var i = 0; i < 9; i++) {
        final item = phq9.items[i];
        await notifier.recordAnswer(phq9, item.id, 0, questionIndex: i + 1);
      }
      final baseline = onboardingBlocks.last;
      await notifier.recordAnswer(baseline, 'q1', 3, questionIndex: 1);
      await notifier.update(
        container
            .read(onboardingProvider)
            .copyWith(step: 5, completedBlocks: <String>{'phq9', 'baseline'}),
      );
      await notifier.update(
        container
            .read(onboardingProvider)
            .copyWith(
              step: 6,
              firstName: 'A',
              categories: <String>{'Physical', 'Reflective'},
            ),
      );
      await notifier.update(
        container
            .read(onboardingProvider)
            .copyWith(step: 7, reminderMinutes: 9 * 60),
      );
      await notifier.update(
        container.read(onboardingProvider).copyWith(step: 8),
      );

      final finalState = container.read(onboardingProvider);
      expect(finalState.step, 8);
      expect(finalState.consent('crisis_detection'), isTrue);
      expect(finalState.consent('tier3_therapist_alert'), isTrue);
      expect(
        finalState.completedBlocks,
        containsAll(<String>['phq9', 'baseline']),
      );
      expect(finalState.answers.length, 10);
      container.dispose();
    },
  );

  testWidgets('warm results show no numbers, totals or severity labels', (
    tester,
  ) async {
    final phq9 = onboardingBlocks.first;
    final answers = <String, int>{
      for (final item in phq9.scoredItems) 'phq9:${item.id}': 3,
    };
    final state = readyState.copyWith(
      step: 5,
      answers: answers,
      completedBlocks: <String>{'phq9'},
    );
    final container = _container(state);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const ResultsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizationsEn();
    expect(find.text(l10n.resultsSummary), findsOneWidget);
    expect(find.text('27'), findsNothing);
    expect(find.text('severe'), findsNothing);
    expect(find.text('Stage 1'), findsNothing);
    container.dispose();
  });

  test('partial results restrict nothing', () {
    final phq9 = onboardingBlocks.first;
    final score = scoreSurvey(phq9, <String, int>{'q9': 3});
    expect(score.complete, isFalse);
    expect(
      restrictionFor(score, therapistConnected: false),
      RestrictionDecision.none,
    );
  });
}
