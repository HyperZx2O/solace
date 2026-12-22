import 'package:solace/features/onboarding/onboarding_state.dart';

/// In-memory persistence for tests. Mirrors the SecureOnboardingPersistence
/// contract without touching platform channels.
class MemoryOnboardingPersistence implements OnboardingPersistence {
  MemoryOnboardingPersistence([this.initial]);

  OnboardingState? initial;
  OnboardingState? written;

  @override
  Future<OnboardingState?> read() async => written ?? initial;

  @override
  Future<void> write(OnboardingState state) async => written = state;
}

final OnboardingState readyState = OnboardingState(
  ready: true,
  step: 1,
  savedAt: DateTime.utc(2026),
);
