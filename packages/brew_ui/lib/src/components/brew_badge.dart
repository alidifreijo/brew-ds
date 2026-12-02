import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';

/// A small marker for the corner of an icon button or a tab.
///
/// Spec: `design-system/catalog.json` › Badge. Count: how many (never more than "99+").
/// Dot: something new. A ring in `color/halo` separates it from what is behind.
/// Never on its own: wrap the control with [BrewBadged].
///
/// Not for words or status labels: use BrewChip.
///
/// ```dart
/// BrewBadged(
///   badge: const BrewBadge.count(2),
///   child: BrewIconButton(icon: Icons.shopping_bag_outlined, label: 'Cart, 2 items', onPressed: openCart),
/// )
/// ```
class BrewBadge extends StatelessWidget {
  const BrewBadge.count(int this.count, {super.key});
  const BrewBadge.dot({super.key}) : count = null;

  final int? count;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ring = Border.all(color: t.colorHalo, width: t.focusGap);
    if (count == null) {
      return Container(
        width: 8 + 2 * t.focusGap,
        height: 8 + 2 * t.focusGap,
        decoration: BoxDecoration(
          color: t.colorSignal,
          shape: BoxShape.circle,
          border: ring,
        ),
      );
    }
    final text = count! > 99 ? '99+' : '$count';
    return Container(
      constraints: BoxConstraints(
        minWidth: 18 + 2 * t.focusGap,
        minHeight: 18 + 2 * t.focusGap,
      ),
      padding: EdgeInsets.symmetric(horizontal: t.spacing3xs + t.focusGap),
      decoration: BoxDecoration(
        color: t.colorObsidian,
        borderRadius: BorderRadius.circular(t.radiusFull),
        border: ring,
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall!
            .copyWith(color: t.colorOnObsidian, height: 1),
      ),
    );
  }
}

/// Puts a [BrewBadge] on the top end corner of [child], and adds the count to what
/// screen readers say ("Open cart, 2 items").
class BrewBadged extends StatelessWidget {
  const BrewBadged({
    super.key,
    required this.badge,
    required this.child,
    this.semanticsValue,
  });

  final BrewBadge badge;
  final Widget child;

  /// Read after the child's label, e.g. "2 items". Defaults to "N new", or "new" for a dot.
  final String? semanticsValue;

  @override
  Widget build(BuildContext context) {
    final value =
        semanticsValue ?? (badge.count == null ? 'new' : '${badge.count} new');
    return Semantics(
      value: value,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          PositionedDirectional(
            top: -4,
            end: -4,
            child: ExcludeSemantics(child: badge),
          ),
        ],
      ),
    );
  }
}
