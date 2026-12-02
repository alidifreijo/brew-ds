import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';
import '../tokens/brew_tokens.g.dart';
import 'brew_badge.dart';
import 'brew_focus_ring.dart';

/// One destination of a [BrewTabBar].
///
/// ```dart
/// BrewTabItem(icon: Icons.shopping_bag_outlined, label: 'Cart', badge: 2)
/// ```
class BrewTabItem {
  const BrewTabItem({required this.icon, required this.label, this.badge});
  final IconData icon;
  final String label;

  /// A count for the icon corner (the cart). Null hides it.
  final int? badge;
}

/// Mobile and tablet navigation: a floating halo capsule with 3 to 5 [BrewTabItem]s.
///
/// Spec: `design-system/catalog.json` › Tab Bar, Tab Item. Inset by `grid/margin`
/// and 12 above the bottom safe area. Labels never disappear. Each item is 64 × 60;
/// the active one fills its 48 × 30 indicator with surface. Order reverses in RTL.
/// Put it in `Scaffold.bottomNavigationBar` with `extendBody: true`.
///
/// ```dart
/// Scaffold(
///   extendBody: true,
///   bottomNavigationBar: BrewTabBar(
///     currentIndex: tab,
///     onTap: (i) => setState(() => tab = i),
///     items: const [
///       BrewTabItem(icon: Icons.local_cafe_outlined, label: 'Shop'),
///       BrewTabItem(icon: Icons.favorite_outline, label: 'Saved'),
///       BrewTabItem(icon: Icons.shopping_bag_outlined, label: 'Cart', badge: 2),
///     ],
///   ),
/// )
/// ```
class BrewTabBar extends StatelessWidget {
  const BrewTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  }) : assert(
         items.length >= 3 && items.length <= 5,
         'A tab bar holds 3 to 5 destinations.',
       );

  final List<BrewTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final vp = BrewViewport.forWidth(MediaQuery.sizeOf(context).width);
    return SafeArea(
      top: false,
      minimum: EdgeInsets.fromLTRB(
        vp.gridMargin,
        0,
        vp.gridMargin,
        t.spacingSm,
      ),
      child: Center(
        heightFactor: 1,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: t.spacingXs,
            vertical: t.spacing2xs,
          ),
          decoration: BoxDecoration(
            color: t.colorHalo,
            borderRadius: BorderRadius.circular(t.radiusFull),
            boxShadow: t.shadowFloat,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < items.length; i++)
                _Tab(
                  item: items[i],
                  active: i == currentIndex,
                  onTap: () => onTap(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatefulWidget {
  const _Tab({required this.item, required this.active, required this.onTap});
  final BrewTabItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ink = widget.active ? t.colorInk : t.colorInkMuted;
    Widget icon = Icon(widget.item.icon, size: t.iconMd, color: ink);
    if (widget.item.badge != null) {
      icon = BrewBadged(
        badge: BrewBadge.count(widget.item.badge!),
        child: icon,
      );
    }
    return Semantics(
      button: true,
      selected: widget.active,
      focusable: true,
      onTap: widget.onTap,
      label: widget.item.badge == null
          ? widget.item.label
          : '${widget.item.label}, ${widget.item.badge}',
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onTap(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3, // Large Content Viewer territory beyond this; the label stays visible
            child: SizedBox(
              width: 64,
              height: 60,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  BrewFocusRing(
                    visible: _focused,
                    radius: t.radiusFull,
                    child: AnimatedContainer(
                      duration: t.motionDurationFast,
                      curve: t.motionEasing,
                      width: 48,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: widget.active
                            ? t.colorSurface
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(t.radiusFull),
                      ),
                      child: icon,
                    ),
                  ),
                  SizedBox(height: t.spacing3xs),
                  Text(
                    widget.item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall!
                        .copyWith(color: ink),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One destination in the desktop [BrewTopBar]. The active one gets the signal line:
/// 2px, 20 wide, centred under the label. The one place signal appears in navigation.
///
/// ```dart
/// BrewNavLink(label: 'Shop', active: true, onTap: openShop)
/// ```
class BrewNavLink extends StatefulWidget {
  const BrewNavLink({
    super.key,
    required this.label,
    required this.onTap,
    this.active = false,
  });
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  State<BrewNavLink> createState() => _BrewNavLinkState();
}

class _BrewNavLinkState extends State<BrewNavLink> {
  bool _hovered = false, _focused = false;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ink = widget.active || _hovered ? t.colorInk : t.colorInkMuted;
    return Semantics(
      link: true,
      selected: widget.active,
      focusable: true,
      onTap: widget.onTap,
      label: widget.label,
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onTap(),
          ),
        },
        child: GestureDetector(
          onTap: widget.onTap,
          child: BrewFocusRing(
            visible: _focused,
            radius: t.radiusSm,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: t.sizeTapTarget),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: t.spacingSm),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.label,
                      style: Theme.of(context).textTheme.labelLarge!
                          .copyWith(color: ink),
                    ),
                    SizedBox(height: t.spacing3xs),
                    Container(
                      width: 20,
                      height: t.focusGap,
                      color: widget.active ? t.colorSignal : Colors.transparent,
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

/// Desktop navigation, `nav/bar-height` high, on canvas, no border, no shadow.
/// Wordmark at the start, [links] in the middle, [actions] (icon buttons) at the end.
/// The groups swap ends in RTL. Use as `Scaffold.appBar` from the desktop
/// breakpoint up; below it, the [BrewTabBar] takes over.
///
/// ```dart
/// BrewTopBar(
///   links: [BrewNavLink(label: 'Shop', active: true, onTap: shop)],
///   actions: [BrewIconButton(icon: Icons.search, label: 'Search', onPressed: search)],
/// )
/// ```
class BrewTopBar extends StatelessWidget implements PreferredSizeWidget {
  const BrewTopBar({
    super.key,
    required this.links,
    required this.actions,
    this.wordmark = 'Brew',
  });

  final String wordmark;
  final List<BrewNavLink> links;
  final List<Widget> actions;

  @override
  Size get preferredSize => Size.fromHeight(BrewViewport.desktop.navBarHeight);

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final vp = BrewViewport.forWidth(MediaQuery.sizeOf(context).width);
    return Container(
      height: vp.navBarHeight,
      color: t.colorCanvas,
      padding: EdgeInsets.symmetric(horizontal: vp.gridMargin),
      child: Row(
        children: [
          Semantics(
            header: true,
            child: Text(
              wordmark,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const Spacer(),
          Row(mainAxisSize: MainAxisSize.min, children: links),
          const Spacer(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) SizedBox(width: t.spacingXs),
                actions[i],
              ],
            ],
          ),
        ],
      ),
    );
  }
}
