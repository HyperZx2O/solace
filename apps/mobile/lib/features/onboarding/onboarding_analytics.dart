import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logging.dart';

/// Step completion and drop-off only. No answers, scores, names, email or
/// free text can reach this interface.
abstract class OnboardingAnalytics {
  void stepCompleted(String step);
  void abandoned(String step);
}

class LocalStepAnalytics implements OnboardingAnalytics {
  @override
  void stepCompleted(String step) => logInfo('onboarding.step_completed $step');

  @override
  void abandoned(String step) => logInfo('onboarding.dropped $step');
}

final onboardingAnalyticsProvider = Provider<OnboardingAnalytics>(
  (ref) => LocalStepAnalytics(),
);
