import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../design/tokens.g.dart';

/// One destination in a desktop sidebar.
class DesktopDestination {
  const DesktopDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Content measure by window width. Replaces the fixed phone-width cap so
/// wide windows use the space instead of centring a narrow column in a void.
double desktopContentMaxWidth(double windowWidth) {
  if (windowWidth >= 1500) return 1080;
  if (windowWidth >= 1200) return 920;
  if (windowWidth >= 900) return 800;
  return 720;
}

/// Centred readable measure for screens that live outside the shells
/// (onboarding, auth, grounding, lock). Caps stretch on wide windows.
class DesktopMeasure extends StatelessWidget {
  const DesktopMeasure({super.key, required this.child, this.maxWidth = 640});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Branded desktop sidebar: wordmark, labelled destinations, pinned footer.
/// Used at ≥900dp where the mobile bottom bar / rail would look lost.
class DesktopSidebar extends StatelessWidget {
  const DesktopSidebar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.footer,
  });

  final List<DesktopDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 248,
      decoration: BoxDecoration(
        color: hero_base,
        border: Border(right: BorderSide(color: hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Text('Solace', style: theme.textTheme.headlineSmall),
          ),
          const Divider(height: 1, color: hairline),
          const SizedBox(height: 12),
          for (var i = 0; i < destinations.length; i++)
            _SidebarItem(
              destination: destinations[i],
              selected: i == selectedIndex,
              onTap: () {
                HapticFeedback.selectionClick();
                onDestinationSelected(i);
              },
            ),
          const Spacer(),
          if (footer != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Divider(height: 1, color: hairline),
            ),
            const SizedBox(height: 8),
            footer!,
          ],
        ],
      ),
    );
  }
}

/// Sidebar footer action. Inset and rounded like the destinations above it;
/// [emphasized] (crisis) gets a contained soft fill so it reads as one calm
/// card instead of an edge-to-edge stretched bar.
class SidebarActionRow extends StatelessWidget {
  const SidebarActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.emphasized = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = emphasized ? accent : body_muted;
    final labelColor = emphasized ? heading : body_muted;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          hoverColor: glass_fill,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: emphasized
                  ? bot_sage_deep.withValues(alpha: 0.35)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: emphasized ? glass_border : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: iconColor),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: labelColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final DesktopDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected ? heading : body_muted;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Semantics(
        button: true,
        selected: selected,
        label: destination.label,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          hoverColor: glass_fill,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: selected ? glass_fill : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? glass_border : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected ? destination.selectedIcon : destination.icon,
                  size: 20,
                  color: selected ? accent : color,
                ),
                const SizedBox(width: 12),
                Text(
                  destination.label,
                  style: theme.textTheme.titleSmall?.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
