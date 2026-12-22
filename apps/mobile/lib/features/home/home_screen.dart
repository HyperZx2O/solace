import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/build_mode.dart';
import '../../design/companion/companion.dart';
import '../onboarding/onboarding_state.dart';
import '../onboarding/scheduled_surveys.dart';
import '../../design/motion/motion.dart';
import '../../design/tokens.g.dart';
import '../../design/widgets/buttons.dart';
import '../../design/widgets/surfaces.dart';
import '../../l10n/app_localizations.dart';
import 'task_checkin_sheets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(onboardingProvider.notifier).restore();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      body: BotanicalBackdrop(child: SafeArea(child: _content(context))),
    );
  }

  Widget _content(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final compact =
        MediaQuery.sizeOf(context).width < 380 ||
        MediaQuery.textScalerOf(context).scale(1) > 1.3;
    // Desktop: primary actions keep a readable measure instead of stretching
    // the full content width.
    final desktop = MediaQuery.sizeOf(context).width >= 900;
    Widget measure(Widget w) => desktop
        ? Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: w,
            ),
          )
        : w;
    final primary = <Widget>[
      if (ref.watch(onboardingProvider).step >= 8)
        GlassSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.resultsSummary, style: theme.textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(l10n.resultsProvisionalStage),
              const SizedBox(height: 8),
              Text(
                ref.read(onboardingProvider).therapistMode == TherapistMode.none
                    ? l10n.therapistLaterBody
                    : l10n.therapistDataNote,
                style: const TextStyle(color: body_muted),
              ),
            ],
          ),
        ),
      if (ref.watch(onboardingProvider).step >= 8) const SizedBox(height: 12),
      if (dueScheduledBlock(ref.watch(onboardingProvider)) != null) ...[
        PrimaryPill(
          label: 'Scheduled check-in',
          onPressed: () => context.go('/scheduled-survey'),
        ),
        const SizedBox(height: 12),
      ],
      if (ref.watch(onboardingProvider).step >= 8 &&
          !ref.watch(onboardingProvider).completedBlocks.contains('gad7')) ...[
        OutlinePill(
          label: 'Anxiety check-in (optional)',
          onPressed: () => context.go('/scheduled-survey?instrument=gad7'),
        ),
        const SizedBox(height: 12),
      ],
      Reveal(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (demoUiAllowed)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: bot_sage_deep.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: hairline),
                        ),
                        child: Text(
                          'Demo space',
                          style: Theme.of(context).textTheme.labelSmall!
                              .copyWith(color: bot_leaf),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text('Your space', style: theme.textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    const Text(
                      'No streaks. No scores. Just today.',
                      style: TextStyle(color: body_muted),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Companion(
              state: CompanionState.calm,
              size: compact ? 88 : 104,
              onTap: () {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text('Right here. Take your time.'),
                      duration: Duration(seconds: 2),
                    ),
                  );
              },
            ),
            const SizedBox(width: 48),
          ],
        ),
      ),
      const SizedBox(height: 24),
      Reveal(
        delay: Motion.stagger,
        child: measure(
          GlassSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.homeFocus, style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                const Text(
                  'A small task, chosen for today. You can stop at any point.',
                  style: TextStyle(color: body_muted),
                ),
                const SizedBox(height: 16),
                PrimaryPill(
                  label: l10n.taskStart,
                  icon: Icons.arrow_forward,
                  onPressed: () => context.push('/task/today'),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Reveal(
        delay: Motion.stagger * 2,
        child: measure(
          OutlinePill(
            label: l10n.homeCheckin,
            icon: Icons.favorite_border,
            onPressed: () => showCheckInSheet(context),
          ),
        ),
      ),
    ];
    final side = <Widget>[
      Reveal(
        delay: Motion.stagger * 3,
        child: Text('Where to next', style: theme.textTheme.titleSmall),
      ),
      const SizedBox(height: 12),
      Reveal(
        delay: Motion.stagger * 4,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 1000
                ? 4
                : constraints.maxWidth >= 640
                ? 3
                : 2;
            final width = (constraints.maxWidth - 10 * (columns - 1)) / columns;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _QuickLink(
                  width: width,
                  icon: Icons.shield_outlined,
                  label: l10n.crisisSafetyPlanTitle,
                  onTap: () => context.push('/safety-plan'),
                ),
                _QuickLink(
                  width: width,
                  icon: Icons.self_improvement,
                  label: 'Grounding',
                  onTap: () => context.push('/grounding/box'),
                ),
                _QuickLink(
                  width: width,
                  icon: Icons.edit_note,
                  label: 'Recovery journal',
                  onTap: () => context.go('/journal/recovery'),
                ),
                _QuickLink(
                  width: width,
                  icon: Icons.insights,
                  label: 'Mood history',
                  onTap: () => context.go('/history/mood'),
                ),
                _QuickLink(
                  width: width,
                  icon: Icons.support_agent_outlined,
                  label: 'AI support',
                  onTap: () => context.push('/chat'),
                ),
              ],
            );
          },
        ),
      ),
      const SizedBox(height: 28),
      Reveal(
        delay: Motion.stagger * 5,
        child: measure(
          GlassSurface(
            child: Row(
              children: [
                const Icon(Icons.phone, color: accent, size: 20),
                const SizedBox(width: 12),
                const Flexible(
                  child: Text(
                    'Here is a number you can call right now.',
                    style: TextStyle(color: body_muted),
                  ),
                ),
                const SizedBox(width: 16),
                TextButton(
                  onPressed: () => context.push('/crisis'),
                  child: const Text('Get help'),
                ),
              ],
            ),
          ),
        ),
      ),
    ];
    const padding = EdgeInsets.fromLTRB(gutter, 12, gutter, gutter + 8);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 820) {
          return ListView(
            padding: padding,
            children: [...primary, const SizedBox(height: 28), ...side],
          );
        }
        // Desktop two-zone: primary flow left, quick links + crisis right.
        return Padding(
          padding: padding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: ListView(children: primary)),
              const SizedBox(width: 24),
              SizedBox(width: 320, child: ListView(children: side)),
            ],
          ),
        );
      },
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.width,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final double width;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: TouchFeedback(
          child: FocusableControl(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onTap();
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: glass_fill,
                  border: Border.all(color: glass_border),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: accent, size: 20),
                    const SizedBox(height: 10),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall!
                          .copyWith(color: heading),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
