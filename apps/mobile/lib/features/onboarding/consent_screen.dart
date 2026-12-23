import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design/tokens.g.dart';
import '../../design/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import '../../sync/queue_item.dart';
import '../../sync/sync_runtime.dart';
import 'onboarding_scaffold.dart';
import 'onboarding_state.dart';

typedef _Label = String Function(AppLocalizations l10n);

class _ConsentRow {
  const _ConsentRow(this.item, this.title, this.description, this.required);

  final String item;
  final _Label title;
  final _Label description;
  final bool required;
}

// Closures resolve localized text at build time, so the rows are not const.
final List<_ConsentRow> _rows = <_ConsentRow>[
  _ConsentRow(
    'mood_task_data',
    (l) => l.consentMoodTask,
    (l) => l.consentMoodTaskDesc,
    false,
  ),
  _ConsentRow(
    'journal_storage',
    (l) => l.consentJournalStorage,
    (l) => l.consentJournalStorageDesc,
    false,
  ),
  _ConsentRow(
    'journal_ai_analysis',
    (l) => l.consentAiAnalysis,
    (l) => l.consentAiAnalysisDesc,
    false,
  ),
  _ConsentRow(
    'crisis_detection',
    (l) => l.consentCrisisDetection,
    (l) => l.consentCrisisDetectionDesc,
    true,
  ),
  _ConsentRow(
    'tier3_therapist_alert',
    (l) => l.consentTier3,
    (l) => l.consentTier3Desc,
    true,
  ),
  _ConsentRow(
    'therapist_data_sharing',
    (l) => l.consentTherapistSharing,
    (l) => l.consentTherapistSharingDesc,
    false,
  ),
];

class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(onboardingProvider.notifier).restore();
  }

  Future<void> _set(String item, bool value) async {
    final current = ref.read(onboardingProvider);
    final consents = Map<String, bool>.from(current.consents);
    final recorded = Map<String, String>.from(current.consentRecordedAt);
    consents[item] = value;
    recorded[item] = DateTime.now().toIso8601String();
    await ref
        .read(onboardingProvider.notifier)
        .update(
          current.copyWith(consents: consents, consentRecordedAt: recorded),
        );
    final runtime = ref.read(syncRuntimeProvider);
    if (runtime == null) return;
    await runtime.enqueue(
      QueueItem(
        clientId: newClientId(),
        kind: 'consent',
        payload: queuePayload(<String, dynamic>{
          'item': item,
          'granted': value,
          'appVersion': consentTextVersion,
        }),
        clientCreatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> _continue() async {
    final current = ref.read(onboardingProvider);
    await ref
        .read(onboardingProvider.notifier)
        .update(current.copyWith(step: 4));
    final runtime = ref.read(syncRuntimeProvider);
    if (runtime != null) {
      for (final item in consentItems) {
        await runtime.enqueue(
          QueueItem(
            clientId: newClientId(),
            kind: 'consent',
            payload: queuePayload(<String, dynamic>{
              'item': item,
              'granted': current.consent(item),
              'appVersion': consentTextVersion,
            }),
            clientCreatedAt: DateTime.now().toUtc(),
          ),
        );
      }
    }
    if (!mounted) return;
    context.push('/onboarding/restriction');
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
      title: l10n.consentTitle,
      onBack: () =>
          context.canPop() ? context.pop() : context.go('/onboarding/disclaimer'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.consentSubtitle),
          const SizedBox(height: 12),
          for (final row in _rows)
            Semantics(
              checked: state.consent(row.item),
              child: SwitchListTile(
                value: state.consent(row.item),
                // Required items are locked on. No decline is hidden: the
                // reason is shown beside the control.
                onChanged: row.required
                    ? null
                    : (value) => _set(row.item, value),
                title: Text(row.title(l10n)),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(row.description(l10n)),
                      const SizedBox(height: 4),
                      Text(
                        row.required
                            ? '${l10n.consentRequiredNote} ${l10n.consentLockedReason}'
                            : l10n.consentOptionalNote,
                        style: Theme.of(context).textTheme.labelSmall!,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 20),
          PrimaryPill(label: l10n.commonContinue, onPressed: _continue),
        ],
      ),
    );
  }
}
