import 'package:flutter_test/flutter_test.dart';
import 'package:solace/features/onboarding/onboarding_state.dart';
import 'package:solace/features/onboarding/scheduled_surveys.dart';
import 'package:solace/features/onboarding/survey/survey_content.dart';

void main() {
  final started = DateTime.utc(2026, 12, 8);

  test('PCL-5 day 2, GAD-7 day 4 opt-in, IES-R day 7', () {
    expect(scheduledBlocks.map((b) => b.scheduledDay), <int?>[2, 4, 7]);
  });

  test('due checks day boundaries, completed blocks, and onboarding step', () {
    OnboardingState at(Duration delta, {Set<String> done = const <String>{}}) =>
        OnboardingState(
          ready: true,
          step: 8,
          onboardingCompletedAt: started,
          completedBlocks: done,
        );

    expect(
      dueScheduledBlock(at(Duration.zero), started.add(Duration(days: 1))),
      isNull,
    );
    expect(
      dueScheduledBlock(
        at(Duration.zero),
        started.add(Duration(days: 2)),
      )?.instrument.name,
      'pcl5',
    );
    expect(
      dueScheduledBlock(
        at(Duration.zero, done: <String>{'pcl5'}),
        started.add(Duration(days: 7)),
      )?.instrument.name,
      'iesr',
    );
    expect(
      dueScheduledBlock(
        at(Duration.zero),
        started.add(Duration(days: 4)),
      )?.instrument.name,
      'pcl5',
    );
    expect(
      dueScheduledBlock(
        OnboardingState(ready: true, step: 4, onboardingCompletedAt: started),
        started.add(Duration(days: 8)),
      ),
      isNull,
    );
  });
}
