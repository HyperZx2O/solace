import 'onboarding_state.dart';
import 'survey/survey_content.dart';

/// First scheduled instrument whose day has arrived. Opt-in blocks are not
/// silently scheduled; a caller must start them explicitly.
SurveyBlock? dueScheduledBlock(OnboardingState state, [DateTime? at]) {
  if (state.step < 8) return null;
  final startedAt = state.onboardingCompletedAt ?? state.savedAt;
  if (startedAt == null) return null;
  final now = at ?? DateTime.now().toUtc();
  final elapsedDays = now.toUtc().difference(startedAt.toUtc()).inDays;
  for (final block in scheduledBlocks) {
    if (block.optIn) continue;
    if (state.completedBlocks.contains(block.instrument.name)) continue;
    if (elapsedDays >= (block.scheduledDay ?? 0)) return block;
  }
  return null;
}

SurveyBlock? optInScheduledBlock(String instrumentName) {
  for (final block in scheduledBlocks) {
    if (block.instrument.name == instrumentName && block.optIn) return block;
  }
  return null;
}
