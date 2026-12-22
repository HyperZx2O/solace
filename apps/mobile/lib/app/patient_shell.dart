import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../core/platform/fast_exit.dart';
import '../design/motion/motion.dart';
import '../design/tokens.g.dart';
import 'desktop_shell.dart';
import 'modal.dart';

/// Desktop keyboard shortcuts for the patient shell (Ctrl+1…4 tabs, Ctrl+H help).
Map<ShortcutActivator, VoidCallback> patientShortcuts(BuildContext context) => {
  const SingleActivator(LogicalKeyboardKey.digit1, control: true): () =>
      context.go('/home'),
  const SingleActivator(LogicalKeyboardKey.digit2, control: true): () =>
      context.go('/journal/recovery'),
  const SingleActivator(LogicalKeyboardKey.digit3, control: true): () =>
      context.go('/history/mood'),
  const SingleActivator(LogicalKeyboardKey.digit4, control: true): () =>
      context.go('/settings'),
  const SingleActivator(LogicalKeyboardKey.keyH, control: true): () =>
      context.push('/crisis'),
};

/// Chrome shared by every signed-in patient screen: bottom navigation plus the
/// always-visible fast exit. On wide layouts (≥640 dp) a NavigationRail replaces
/// the bottom bar when the current route is one of the exact tab routes.
class PatientShell extends StatelessWidget {
  const PatientShell({super.key, required this.child});

  final Widget child;

  static const _tabs = <_Tab>[
    _Tab('/home', 'Home', Icons.spa_outlined, Icons.spa),
    _Tab(
      '/journal/recovery',
      'Journal',
      Icons.edit_note_outlined,
      Icons.edit_note,
    ),
    _Tab('/history/mood', 'History', Icons.insights_outlined, Icons.insights),
    _Tab('/settings', 'Settings', Icons.tune_outlined, Icons.tune),
  ];

  int _indexFor(String location) {
    return _tabs.indexWhere((t) => t.path == location);
  }

  static bool _isTab(String location) => _tabs.any((t) => t.path == location);

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final isTab = _isTab(location);
    final windowWidth = MediaQuery.sizeOf(context).width;
    final wide = windowWidth >= 640;

    // Desktop layout (≥900dp): branded sidebar + scaled content measure.
    if (windowWidth >= 900 && isTab) {
      final index = _indexFor(location);
      return Scaffold(
        backgroundColor: hero_base,
        body: Row(
          children: [
            _InertWhenModal(
              child: DesktopSidebar(
                destinations: [
                  for (final tab in _tabs)
                    DesktopDestination(
                      label: tab.label,
                      icon: tab.icon,
                      selectedIcon: tab.selectedIcon,
                    ),
                ],
                selectedIndex: index,
                onDestinationSelected: (i) => context.go(_tabs[i].path),
                footer: Column(
                  children: [
                    SidebarActionRow(
                      icon: Icons.phone_outlined,
                      label: 'Get help now',
                      emphasized: true,
                      onTap: () => context.push('/crisis'),
                    ),
                    SidebarActionRow(
                      icon: Icons.close,
                      label: 'Fast exit',
                      onTap: fastExit,
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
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

    // Wide layout with tab route → show NavigationRail + centered content cap.
    if (wide && isTab) {
      final index = _indexFor(location);
      return Scaffold(
        backgroundColor: hero_base,
        body: Stack(
          children: [
            Row(
              children: [
                _InertWhenModal(
                  child: NavigationRail(
                    selectedIndex: index,
                    onDestinationSelected: (i) {
                      HapticFeedback.selectionClick();
                      context.go(_tabs[i].path);
                    },
                    labelType: NavigationRailLabelType.all,
                    backgroundColor: hero_base,
                    destinations: [
                      for (final tab in _tabs)
                        NavigationRailDestination(
                          icon: Icon(tab.icon),
                          selectedIcon: Icon(tab.selectedIcon),
                          label: Text(tab.label),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: child,
                    ),
                  ),
                ),
              ],
            ),
            const Positioned(top: 8, right: 8, child: FastExitButton()),
          ],
        ),
      );
    }

    // Compact layout: use bottom navigation bar for tab routes; hide rail.
    // Detail routes on desktop still get the scaled measure, not full-bleed.
    final cappedChild = windowWidth >= 900
        ? Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: desktopContentMaxWidth(windowWidth),
              ),
              child: child,
            ),
          )
        : child;
    return Scaffold(
      backgroundColor: hero_base,
      body: Stack(
        children: [
          cappedChild,
          const Positioned(top: 8, right: 8, child: FastExitButton()),
        ],
      ),
      bottomNavigationBar: isTab
          ? _InertWhenModal(
              child: NavigationBar(
                selectedIndex: _indexFor(location),
                onDestinationSelected: (index) {
                  HapticFeedback.selectionClick();
                  context.go(_tabs[index].path);
                },
                destinations: [
                  for (final tab in _tabs)
                    NavigationDestination(
                      icon: Icon(tab.icon),
                      selectedIcon: Icon(tab.selectedIcon),
                      label: tab.label,
                    ),
                ],
              ),
            )
          : null,
    );
  }
}

/// Makes its child untappable and dimmed while a patient-space modal is open.
class _InertWhenModal extends StatelessWidget {
  const _InertWhenModal({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: modalOpen,
      builder: (context, depth, _) {
        final blocked = depth > 0;
        return IgnorePointer(
          ignoring: blocked,
          child: AnimatedOpacity(
            opacity: blocked ? 0.35 : 1,
            duration: Motion.fast,
            child: child,
          ),
        );
      },
    );
  }
}

class _Tab {
  const _Tab(this.path, this.label, this.icon, this.selectedIcon);

  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
