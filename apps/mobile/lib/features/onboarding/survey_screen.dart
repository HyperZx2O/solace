import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design/tokens.g.dart';
import '../../design/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import '../../sync/queue_item.dart';
import '../../sync/sync_runtime.dart';
import 'onboarding_analytics.dart';
import 'onboarding_scaffold.dart';
import 'onboarding_state.dart';
import 'survey/survey_content.dart';
import 'survey/survey_strings.g.dart';

class SurveyScreen extends ConsumerStatefulWidget {
  const SurveyScreen({
    super.key,
    this.blocks,
    this.completeRoute = '/onboarding/survey/closing',
    this.transitionRoute = '/onboarding/survey/transition',
    this.exitRoute = '/onboarding/restriction',
  });

  /// Defaults to onboarding intake. Scheduled check-ins pass one block and a
  /// return route; the question rendering, saving and validation are shared.
  final List<SurveyBlock>? blocks;
  final String completeRoute;
  final String transitionRoute;
  final String exitRoute;

  @override
  ConsumerState<SurveyScreen> createState() => _SurveyScreenState();
}

class _SurveyScreenState extends ConsumerState<SurveyScreen> {
  bool _resumeDismissed = false;

  List<SurveyBlock> get _blocks => widget.blocks ?? onboardingBlocks;

  @override
  void initState() {
    super.initState();
    ref.read(onboardingProvider.notifier).restore();
  }

  List<String> _optionKeys(SurveyItem item) {
    if (item.id == 'functional') {
      return const <String>[
        'surveyFunctional0',
        'surveyFunctional1',
        'surveyFunctional2',
        'surveyFunctional3',
      ];
    }
    return optionKeys(item.scale);
  }

  Future<void> _answer(SurveyBlock block, SurveyItem item, int value) async {
    final state = ref.read(onboardingProvider);
    final nextIndex = state.questionIndex + 1;
    await ref
        .read(onboardingProvider.notifier)
        .recordAnswer(
          block,
          item.id,
          value,
          questionIndex: nextIndex,
          item9Positive:
              block.instrument == SurveyInstrument.phq9 &&
              item.id == 'q9' &&
              value >= 1,
        );
    ref.read(onboardingAnalyticsProvider).stepCompleted('survey.answer');
    if (!mounted) return;
    setState(() {});
    if (block.instrument == SurveyInstrument.phq9 &&
        item.id == 'q9' &&
        value >= 1) {
      await _showItem9Overlay();
    }
  }

  Future<void> _showItem9Overlay() async {
    final l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: hero_base,
        title: Text(l10n.surveyItem9Title),
        content: Text(l10n.surveyItem9Body),
        actions: <Widget>[
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await postponeAndOpenGrounding(context, ref);
            },
            child: Text(l10n.surveyItem9Help),
          ),
          PrimaryPill(
            label: l10n.surveyItem9Continue,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _advance(SurveyBlock block) async {
    ref.read(onboardingAnalyticsProvider).stepCompleted('survey.block');
    final current = ref.read(onboardingProvider);
    final completed = <String>{
      ...current.completedBlocks,
      block.instrument.name,
    };
    final index = _blocks.indexWhere((b) => b.instrument == block.instrument);
    final next = index >= 0 && index + 1 < _blocks.length
        ? _blocks[index + 1]
        : null;
    await ref
        .read(onboardingProvider.notifier)
        .update(
          current.copyWith(
            completedBlocks: completed,
            activeBlock: next?.instrument.name ?? block.instrument.name,
            questionIndex: 0,
            step: next == null ? 5 : current.step,
          ),
        );
    final runtime = ref.read(syncRuntimeProvider);
    if (runtime != null) {
      await runtime.enqueue(
        QueueItem(
          clientId: newClientId(),
          kind: 'survey_response',
          payload: queuePayload(<String, dynamic>{
            'instrument': block.instrument.name,
            'responses': current.answersFor(block),
            'clientCreatedAt': DateTime.now().toUtc().toIso8601String(),
          }),
          clientCreatedAt: DateTime.now().toUtc(),
        ),
      );
    }
    if (!mounted) return;
    context.go(next == null ? widget.completeRoute : widget.transitionRoute);
  }

  Future<void> _back(SurveyBlock block) async {
    final current = ref.read(onboardingProvider);
    if (current.questionIndex > 0) {
      await ref
          .read(onboardingProvider.notifier)
          .update(current.copyWith(questionIndex: current.questionIndex - 1));
      return;
    }
    final index = _blocks.indexWhere((b) => b.instrument == block.instrument);
    if (index <= 0) {
      context.go(widget.exitRoute);
      return;
    }
    final previous = _blocks[index - 1];
    await ref
        .read(onboardingProvider.notifier)
        .update(
          current.copyWith(
            activeBlock: previous.instrument.name,
            questionIndex: previous.items.length - 1,
          ),
        );
  }

  Future<void> _leave() async {
    ref.read(onboardingAnalyticsProvider).abandoned('survey');
    await ref.read(onboardingProvider.notifier).postpone();
    if (!mounted) return;
    context.go('/open');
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
    final block = _blocks.length == 1
        ? _blocks.first
        : (blockByKey(state.activeBlock) ?? _blocks.first);
    if (block.eventKey != null &&
        state.eventName.isEmpty &&
        state.questionIndex == 0) {
      return _EventNameStep(block: block);
    }
    final items = block.items;
    final index = state.questionIndex.clamp(0, items.length - 1);
    final item = items[index];
    final remaining =
        items.skip(index).where((i) => !i.unscored).length * surveyItemSeconds;
    final answer = state.answer(block.instrument, item.id);

    return OnboardingScaffold(
      title: l10n.surveyTitle,
      onBack: () => _back(block),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (index == 0) ...[
            Text(
              '${l10n.surveyEstimated} ${block.estimatedMinutes} ${l10n.surveyMinutes}',
              style: const TextStyle(color: body_muted),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            '$remaining ${l10n.surveyTimeLeft}',
            style: const TextStyle(color: body_muted),
          ),
          if (state.questionIndex > 0 && !_resumeDismissed) ...[
            const SizedBox(height: 12),
            Card(
              color: glass_fill,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.surveyResumeTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(l10n.surveyResumeBody),
                    TextButton(
                      onPressed: () => setState(() => _resumeDismissed = true),
                      child: Text(l10n.commonContinue),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(surveyText(l10n, block.stemKey)),
          const SizedBox(height: 12),
          Text(
            surveyText(l10n, item.textKey),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          if (surveyGroupedLayout)
            for (final grouped in items.take(4))
              _Options(
                item: grouped,
                keys: _optionKeys(grouped),
                selected: state.answer(block.instrument, grouped.id),
                onSelect: (value) => _answer(block, grouped, value),
              )
          else
            _Options(
              item: item,
              keys: _optionKeys(item),
              selected: answer,
              onSelect: (value) => _answer(block, item, value),
            ),
          const SizedBox(height: 24),
          PrimaryPill(
            label: index + 1 < items.length
                ? l10n.commonContinue
                : l10n.commonContinue,
            onPressed: answer != null || surveyGroupedLayout
                ? () => _advance(block)
                : null,
          ),
          const SizedBox(height: 12),
          OutlinePill(label: l10n.surveyBack, onPressed: () => _back(block)),
          const SizedBox(height: 8),
          AccentLink(label: l10n.surveyComeBackLater, onPressed: _leave),
          const SizedBox(height: 8),
          AccentLink(
            label: l10n.welcomeHelpNow,
            onPressed: () => postponeAndOpenGrounding(context, ref),
          ),
        ],
      ),
    );
  }
}

class _Options extends StatelessWidget {
  const _Options({
    required this.item,
    required this.keys,
    required this.selected,
    required this.onSelect,
  });

  final SurveyItem item;
  final List<String> keys;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: surveyText(l10n, item.textKey),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < keys.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: () => onSelect(i),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: selected == i ? accent : hairline_strong,
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(surveyText(l10n, keys[i])),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EventNameStep extends ConsumerStatefulWidget {
  const _EventNameStep({required this.block});

  final SurveyBlock block;

  @override
  ConsumerState<_EventNameStep> createState() => _EventNameStepState();
}

class _EventNameStepState extends ConsumerState<_EventNameStep> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save({required bool skip}) async {
    final current = ref.read(onboardingProvider);
    await ref
        .read(onboardingProvider.notifier)
        .update(
          current.copyWith(eventName: skip ? '' : _controller.text.trim()),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OnboardingScaffold(
      title: l10n.surveyTitle,
      onBack: () => context.canPop()
          ? context.pop()
          : context.go('/onboarding/restriction'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          Text(surveyText(l10n, widget.block.eventKey!)),
          const SizedBox(height: 8),
          Text(
            surveyText(l10n, 'surveyIesrEventHint'),
            style: const TextStyle(color: body_muted),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              labelText: surveyText(l10n, 'surveyIesrEvent'),
            ),
          ),
          const SizedBox(height: 20),
          PrimaryPill(
            label: l10n.commonContinue,
            onPressed: () async {
              await _save(skip: false);
              if (mounted) setState(() {});
            },
          ),
          const SizedBox(height: 8),
          OutlinePill(
            label: surveyText(l10n, 'surveyIesrEventSkip'),
            onPressed: () async {
              await _save(skip: true);
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
    );
  }
}

class SurveyTransitionScreen extends StatelessWidget {
  const SurveyTransitionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OnboardingScaffold(
      title: l10n.surveyTransitionTitle,
      onBack: () => context.go('/onboarding/survey'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 40),
          Text(
            l10n.surveyTransitionTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text(l10n.surveyTransitionBody),
          const SizedBox(height: 32),
          PrimaryPill(
            label: l10n.commonContinue,
            onPressed: () => context.go('/onboarding/survey'),
          ),
        ],
      ),
    );
  }
}

class SurveyClosingScreen extends ConsumerStatefulWidget {
  const SurveyClosingScreen({super.key});

  @override
  ConsumerState<SurveyClosingScreen> createState() =>
      _SurveyClosingScreenState();
}

class _SurveyClosingScreenState extends ConsumerState<SurveyClosingScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1400), () async {
      if (!mounted) return;
      final current = ref.read(onboardingProvider);
      await ref
          .read(onboardingProvider.notifier)
          .update(current.copyWith(step: 6));
      if (!mounted) return;
      context.push('/onboarding/results');
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: hero_base,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 44,
              height: 44,
              child: CircularProgressIndicator(color: accent),
            ),
            const SizedBox(height: 20),
            busyLabel(context, l10n.surveyClosingBody),
          ],
        ),
      ),
    );
  }
}
