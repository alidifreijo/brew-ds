import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';

/// One row of a list: an order, a setting, an address, a coffee in the cart.
///
/// Spec: `design-system/catalog.json` › List Item. Leading slot (a 40 thumbnail, an
/// icon, a checkbox), title, optional supporting text, trailing slot (chevron by
/// default; a price, a toggle, a stepper…). A `radius/sm` squircle that nests in a
/// [BrewListGroup]. Hover: surface. Focus: a ring inside the row. Slots swap in RTL.
///
/// ```dart
/// BrewListItem(
///   leading: const Icon(Icons.receipt_long_outlined),
///   title: 'Orders',
///   supporting: '2 on the way',
///   onTap: openOrders,
/// )
/// ```
class BrewListItem extends StatefulWidget {
  const BrewListItem({
    super.key,
    required this.title,
    this.supporting,
    this.leading,
    this.trailing,
    this.onTap,
    this.showChevron = true,
  });

  final String title;
  final String? supporting;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// The default trailing for drill-in rows. It mirrors in RTL.
  final bool showChevron;

  @override
  State<BrewListItem> createState() => _BrewListItemState();
}

class _BrewListItemState extends State<BrewListItem> {
  bool _hovered = false, _focused = false;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    final tappable = widget.onTap != null;
    final trailing =
        widget.trailing ??
        (tappable && widget.showChevron
            ? Icon(Icons.chevron_right, size: t.iconMd, color: t.colorInkMuted)
            : null);
    final row = AnimatedContainer(
      duration: t.motionDurationFast,
      curve: t.motionEasing,
      constraints: BoxConstraints(minHeight: t.sizeTapTarget + t.spacingXs),
      padding: EdgeInsets.symmetric(
        horizontal: t.spacingSm,
        vertical: t.spacingXs,
      ),
      decoration: BoxDecoration(
        color: _hovered && tappable ? t.colorSurface : Colors.transparent,
        borderRadius: BorderRadius.circular(t.radiusSm),
        border: _focused
            ? Border.all(
                color: t.colorFocusRing,
                width: t.focusOuter - t.focusGap,
              )
            : null,
      ),
      child: Row(
        children: [
          if (widget.leading != null) ...[
            widget.leading!,
            SizedBox(width: t.spacingSm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.title,
                  style: text.labelLarge!.copyWith(color: t.colorInk),
                ),
                if (widget.supporting != null)
                  Text(
                    widget.supporting!,
                    style: text.bodyMedium!.copyWith(color: t.colorInkMuted),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[SizedBox(width: t.spacingSm), trailing],
        ],
      ),
    );
    if (!tappable) return row;
    return Semantics(
      button: true,
      focusable: true,
      onTap: widget.onTap,
      label: [widget.title, ?widget.supporting].join(', '),
      excludeSemantics: widget.trailing == null,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onTap!(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: row,
        ),
      ),
    );
  }
}

/// A titled panel of list items: a halo squircle (`radius/md`) padded by `border/lg`,
/// so each `radius/sm` row nests inside it. No dividers.
///
/// ```dart
/// BrewListGroup(
///   header: 'Account',
///   children: [BrewListItem(title: 'Orders', onTap: openOrders)],
/// )
/// ```
class BrewListGroup extends StatelessWidget {
  const BrewListGroup({super.key, required this.children, this.header});

  final String? header;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (header != null)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: t.spacingLg,
              bottom: t.spacingXs,
            ),
            child: Semantics(
              header: true,
              child: Text(
                header!,
                style: Theme.of(context).textTheme.labelLarge!
                    .copyWith(color: t.colorInkMuted),
              ),
            ),
          ),
        Container(
          padding: EdgeInsets.all(t.borderLg),
          decoration: BoxDecoration(
            color: t.colorHalo,
            borderRadius: BorderRadius.circular(t.radiusMd),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ],
    );
  }
}
