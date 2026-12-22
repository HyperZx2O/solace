import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design/tokens.g.dart';
import '../../design/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import 'onboarding_state.dart';
import 'scheduled_surveys.dart';
import 'survey/survey_content.dart';
import 'survey_screen.dart';

/// Scheduled Day-2 / Day-4 / Day-7 instruments. GAD-7 is reachable only when
/// explicitly opted in; no push notifications are sent for scheduled blocks.
class ScheduledSurveyScreen extends ConsumerStatefulWidget {
  const ScheduledSurveyScreen({super.key, this.instrumentName});

  final String? instrumentName;

  @override
  ConsumerState<ScheduledSurveyScreen> createState() =>
      _ScheduledSurveyScreenState();
}

class _ScheduledSurveyScreenState extends ConsumerState<ScheduledSurveyScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(onboardingProvider.notifier).restore();
  }

  SurveyBlock? _block(OnboardingState state) {
    final requested = widget.instrumentName;
    if (requested != null) {
      for (final block in scheduledBlocks) {
        if (block.instrument.name == requested) return block;
      }
      return null;
    }
    return dueScheduledBlock(state);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(onboardingProvider);
    final block = _block(state);
    if (block == null) {
      return Scaffold(
        backgroundColor: hero_base,
        appBar: AppBar(title: Text(l10n.surveyTitle)),
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('No scheduled check-in today.'),
                const SizedBox(height: 16),
                PrimaryPill(
                  label: l10n.commonContinue,
                  onPressed: () => context.go('/home'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return SurveyScreen(
      key: ValueKey<String>(block.instrument.name),
      blocks: <SurveyBlock>[block],
      completeRoute: '/home',
      exitRoute: '/home',
    );
  }
}
