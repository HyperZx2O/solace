import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../core/platform/fast_exit.dart';
import '../design/tokens.g.dart';
import 'desktop_shell.dart';

/// Desktop keyboard shortcuts for the therapist shell (Ctrl+1/2).
Map<ShortcutActivator, VoidCallback> therapistShortcuts(BuildContext context) =>
    {
      const SingleActivator(LogicalKeyboardKey.digit1, control: true): () =>
          context.go('/t/patients'),
      const SingleActivator(LogicalKeyboardKey.digit2, control: true): () =>
          context.go('/t/settings'),
    };

/// Desktop chrome for signed-in therapist screens: the same branded sidebar
/// as the patient shell. Below 900dp screens keep their own AppBars.
class TherapistShell extends StatelessWidget {
  const TherapistShell({super.key, required this.child});

  final Widget child;

  static const _destinations = <DesktopDestination>[
    DesktopDestination(
      label: 'Patients',
      icon: Icons.people_outline,
      selectedIcon: Icons.people,
    ),
    DesktopDestination(
      label: 'Settings',
      icon: Icons.tune_outlined,
      selectedIcon: Icons.tune,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final windowWidth = MediaQuery.sizeOf(context).width;
    if (windowWidth < 900) return child;

    final location = GoRouterState.of(context).matchedLocation;
    final selected = location.startsWith('/t/settings') ? 1 : 0;
    return Scaffold(
      backgroundColor: hero_base,
      body: Row(
        children: [
          DesktopSidebar(
            destinations: _destinations,
            selectedIndex: selected,
            onDestinationSelected: (i) =>
                context.go(i == 1 ? '/t/settings' : '/t/patients'),
            footer: Column(
              children: [
                SidebarActionRow(
                  icon: Icons.close,
                  label: 'Fast exit',
                  onTap: fastExit,
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: desktopContentMaxWidth(windowWidth),
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
