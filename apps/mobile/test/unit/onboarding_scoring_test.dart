import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:solace/features/onboarding/account_screen.dart';
import 'package:solace/features/onboarding/onboarding_state.dart';
import 'package:solace/features/onboarding/survey/survey_content.dart';
import 'package:solace/features/onboarding/survey/survey_scoring.dart';

import '../onboarding/fakes.dart';

void main() {
  final onboarding = onboardingBlocks;
  final phq9 = onboarding.first;
  final baseline = onboarding.last;
  final pcl5 = scheduledBlocks[0];
  final gad7 = scheduledBlocks[1];
  final iesr = scheduledBlocks[2];

  Map<String, int> answers(SurveyBlock block, int value) => <String, int>{
    for (final item in block.scoredItems) item.id: value,
  };

  group('scoring', () {
    test('PHQ-9 total and maximum', () {
      final score = scoreSurvey(phq9, answers(phq9, 3));
      expect(score.total, 27);
      expect(score.max, 27);
      expect(score.complete, isTrue);
    });

    test('item 9 triggers at 1, not at 0', () {
      final base = answers(phq9, 0);
      expect(scoreSurvey(phq9, base).item9Positive, isFalse);
      base['q9'] = 1;
      expect(scoreSurvey(phq9, base).item9Positive, isTrue);
    });

    test('PCL-5 total, clusters and DSM-5 provisional rule', () {
      final score = scoreSurvey(pcl5, answers(pcl5, 4));
      expect(score.total, 80);
      expect(score.max, 80);
      expect(score.pcl5Provisional, isTrue);
      expect(score.clusterTotals[PclCluster.b], 20);
      expect(score.clusterTotals[PclCluster.c], 8);
      expect(score.clusterTotals[PclCluster.d], 28);
      expect(score.clusterTotals[PclCluster.e], 24);

      final weak = answers(pcl5, 1);
      weak['q1'] = 2;
      expect(scoreSurvey(pcl5, weak).pcl5Provisional, isFalse);
    });

    test('GAD-7 total and IES-R subscale means', () {
      expect(scoreSurvey(gad7, answers(gad7, 3)).total, 21);
      final score = scoreSurvey(iesr, answers(iesr, 4));
      expect(score.total, 88);
      for (final subscale in IesrSubscale.values) {
        expect(score.subscaleMeans[subscale], 4.0);
      }
    });

    test('baseline uses scale C with five options', () {
      expect(baseline.maxScore, 4);
      expect(optionKeys(AnswerScale.c).length, 5);
    });

    test('partial or unclear results default lower', () {
      final partial = <String, int>{'q1': 3, 'q9': 3};
      final score = scoreSurvey(phq9, partial);
      expect(score.complete, isFalse);
      expect(
        restrictionFor(score, therapistConnected: false),
        RestrictionDecision.none,
      );
      final complete = scoreSurvey(phq9, answers(phq9, 3));
      expect(
        restrictionFor(complete, therapistConnected: false),
        RestrictionDecision.mostRestrictiveDisclosed,
      );
      expect(
        restrictionFor(complete, therapistConnected: true),
        RestrictionDecision.none,
      );
    });

    test('stage safe default is always stage 1', () {
      expect(stageFor([scoreSurvey(phq9, answers(phq9, 3))]), 1);
    });
  });

  group('onboarding state', () {
    test('required consents default on, optional default off', () {
      const state = OnboardingState(ready: true);
      expect(state.consent('crisis_detection'), isTrue);
      expect(state.consent('tier3_therapist_alert'), isTrue);
      expect(state.consent('journal_storage'), isFalse);
    });

    test(
      'answers, progress and consent version survive a cold start',
      () async {
        final persistence = MemoryOnboardingPersistence();
        final now = DateTime.utc(2026, 1, 2);
        final saved = OnboardingState(
          ready: true,
          step: 4,
          questionIndex: 6,
          consents: <String, bool>{'journal_storage': true},
          consentRecordedAt: <String, String>{
            'journal_storage': now.toIso8601String(),
          },
          answers: <String, int>{'phq9:q1': 2},
          savedAt: now,
        );
        await persistence.write(saved);
        final restored = await persistence.read();
        expect(restored?.step, 4);
        expect(restored?.questionIndex, 6);
        expect(restored?.answer(SurveyInstrument.phq9, 'q1'), 2);
        expect(restored?.consent('journal_storage'), isTrue);
        final json =
            jsonDecode(jsonEncode(restored!.toJson())) as Map<String, dynamic>;
        expect(json['consentTextVersion'], consentTextVersion);
        expect(
          json['consentRecordedAt']['journal_storage'],
          now.toIso8601String(),
        );
      },
    );
  });

  group('account validation', () {
    test('age gate, email and password rules', () {
      expect(validEmail('name@example.org'), isTrue);
      expect(validEmail('not-an-email'), isFalse);
      expect(validPassword('long-enough-12'), isTrue);
      expect(validPassword('short1'), isFalse);
      expect(validPassword('letters only'), isFalse);
    });
  });
}
