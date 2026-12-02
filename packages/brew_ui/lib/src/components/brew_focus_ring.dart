import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';

/// Draws the Brew focus ring around [child] when [visible]:
/// a `focus/gap` of air, then a ring out to `focus/outer` in `color/focus-ring`.
/// It is painted outside the child, so showing it never moves the layout.
class BrewFocusRing extends StatelessWidget {
  const BrewFocusRing({
    super.key,
    required this.visible,
    required this.radius,
    required this.child,
  });

  final bool visible;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (visible)
          Positioned(
            left: -t.focusOuter,
            top: -t.focusOuter,
            right: -t.focusOuter,
            bottom: -t.focusOuter,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius + t.focusOuter),
                  border: Border.all(
                    color: t.colorFocusRing,
                    width: t.focusOuter - t.focusGap,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
