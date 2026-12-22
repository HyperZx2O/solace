import 'package:flutter/material.dart';

import '../design/motion/motion.dart';

/// Page transition: a short fade with a 2% rise. Transform + opacity only.
class SolacePageTransitionsBuilder extends PageTransitionsBuilder {
  const SolacePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (Motion.reduced(context)) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Motion.entrance,
      reverseCurve: Curves.easeInCubic,
    );
    // Desktop: crisp scale-fade, no vertical slide (native window feel).
    if (MediaQuery.sizeOf(context).width >= 900) {
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.985, end: 1).animate(curved),
          child: child,
        ),
      );
    }
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.02),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
