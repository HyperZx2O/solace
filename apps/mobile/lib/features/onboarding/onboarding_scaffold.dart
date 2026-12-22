import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/desktop_shell.dart';
import '../../design/tokens.g.dart';
import '../../l10n/app_localizations.dart';
import 'onboarding_state.dart';

/// Every onboarding screen keeps crisis tools one tap away, offline and
/// without an account. Nothing here calls the API or reads health state.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    required this.title,
    required this.child,
    this.onBack,
    this.bottom,
  });

  final String title;
  final Widget child;
  final VoidCallback? onBack;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed:
              onBack ??
              () => context.canPop()
                  ? context.pop()
                  : context.go('/onboarding/welcome'),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(gutter),
                child: DesktopMeasure(child: child),
              ),
            ),
            ?bottom,
            const Divider(height: 1, color: hairline),
            DesktopMeasure(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: gutter,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: TextButton(
                          onPressed: () => context.push('/crisis'),
                          child: Text(l10n.commonCrisisNumbers),
                        ),
                      ),
                    ),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: TextButton(
                          onPressed: () => context.push('/grounding/box'),
                          child: Text(l10n.commonGrounding),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The alternate path postpones onboarding; it never records a skip.
Future<void> postponeAndOpenGrounding(
  BuildContext context,
  WidgetRef ref,
) async {
  await ref.read(onboardingProvider.notifier).postpone();
  if (!context.mounted) return;
  // The grounding screen is fully local: no login, no network, no AI.
  context.push('/grounding/box');
}

/// Offline notice shown beside any form that needs the network.
Widget offlineNotice(BuildContext context) {
  return Semantics(
    liveRegion: true,
    child: Text(
      AppLocalizations.of(context).commonOfflineNotice,
      style: const TextStyle(color: body_muted),
    ),
  );
}

Widget busyLabel(BuildContext context, String label) => Semantics(
  liveRegion: true,
  child: Text(label, style: const TextStyle(color: body_muted)),
);
