import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

/// Smooth 200 ms ease-out slide + fade route respecting system reduce-motion.
class WmPageRoute<T> extends PageRouteBuilder<T> {
  WmPageRoute({
    required WidgetBuilder builder,
    super.settings,
  }) : super(
          transitionDuration: WmMotion.duration,
          reverseTransitionDuration: WmMotion.duration,
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final reduce =
                MediaQuery.maybeDisableAnimationsOf(context) ?? false;
            if (reduce) return child;

            final curved = CurvedAnimation(
              parent: animation,
              curve: WmMotion.curve,
              reverseCurve: Curves.easeIn,
            );

            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.05, 0),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}
