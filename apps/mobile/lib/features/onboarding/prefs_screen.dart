import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design/tokens.g.dart';
import '../../design/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import 'onboarding_analytics.dart';
import 'onboarding_scaffold.dart';
import 'onboarding_state.dart';

const List<String> taskCategories = <String>[
  'Physical',
  'Creative',
  'Social',
  'Reflective',
  'Routine',
];

String categoryLabel(AppLocalizations l10n, String category) =>
    switch (category) {
      'Physical' => l10n.prefsCategoryPhysical,
      'Creative' => l10n.prefsCategoryCreative,
      'Social' => l10n.prefsCategorySocial,
      'Reflective' => l10n.prefsCategoryReflective,
      'Routine' => l10n.prefsCategoryRoutine,
      _ => throw ArgumentError('Unknown category: $category'),
    };

class PrefsScreen extends ConsumerStatefulWidget {
  const PrefsScreen({super.key});

  @override
  ConsumerState<PrefsScreen> createState() => _PrefsScreenState();
}

class _PrefsScreenState extends ConsumerState<PrefsScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(onboardingProvider.notifier).restore();
    ref.read(onboardingAnalyticsProvider).stepCompleted('prefs');
  }

  Future<void> _save({required int step}) async {
    final current = ref.read(onboardingProvider);
    await ref
        .read(onboardingProvider.notifier)
        .update(current.copyWith(step: step));
  }

  Future<void> _pickTime() async {
    final state = ref.read(onboardingProvider);
    final initial = TimeOfDay(
      hour: state.reminderMinutes ~/ 60,
      minute: state.reminderMinutes % 60,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null || !mounted) return;
    await ref
        .read(onboardingProvider.notifier)
        .update(
          ref
              .read(onboardingProvider)
              .copyWith(reminderMinutes: picked.hour * 60 + picked.minute),
        );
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
    final reminder = TimeOfDay(
      hour: state.reminderMinutes ~/ 60,
      minute: state.reminderMinutes % 60,
    );
    return OnboardingScaffold(
      title: l10n.prefsTitle,
      onBack: () =>
          context.canPop() ? context.pop() : context.go('/onboarding/results'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.prefsSubtitle),
          const SizedBox(height: 16),
          for (final category in taskCategories)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                height: 48,
                child: FilterChip(
                  label: Text(categoryLabel(l10n, category)),
                  selected: state.categories.contains(category),
                  onSelected: (selected) async {
                    final current = ref.read(onboardingProvider);
                    final next = <String>{...current.categories};
                    if (selected) {
                      next.add(category);
                    } else {
                      next.remove(category);
                    }
                    await ref
                        .read(onboardingProvider.notifier)
                        .update(current.copyWith(categories: next));
                  },
                ),
              ),
            ),
          const SizedBox(height: 24),
          Text(
            l10n.prefsReminder,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(reminder.format(context)),
          const SizedBox(height: 8),
          OutlinePill(label: l10n.prefsReminderChange, onPressed: _pickTime),
          const SizedBox(height: 8),
          Text(
            l10n.prefsReminderNote,
            style: const TextStyle(color: body_muted),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.prefsSurveyNotifications,
            style: const TextStyle(color: body_muted),
          ),
          const SizedBox(height: 24),
          PrimaryPill(
            label: l10n.commonContinue,
            onPressed: () async {
              final router = GoRouter.of(context);
              await _save(step: 8);
              router.push('/onboarding/therapist');
            },
          ),
        ],
      ),
    );
  }
}
