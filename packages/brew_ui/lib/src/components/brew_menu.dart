import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';
import 'brew_button.dart';

/// One entry of a [BrewMenu]. Use [BrewMenuItem.separator] to group entries.
///
/// ```dart
/// BrewMenuItem(label: 'Express', value: 'exp', hint: 'Tomorrow')
/// BrewMenuItem.separator()
/// ```
class BrewMenuItem<T> {
  const BrewMenuItem({
    required this.label,
    required this.value,
    this.hint,
    this.danger = false,
    this.enabled = true,
  }) : isSeparator = false;
  const BrewMenuItem.separator()
    : label = '',
      value = null,
      hint = null,
      danger = false,
      enabled = false,
      isSeparator = true;

  final String label;
  final T? value;

  /// A short value on the end side ("Thu").
  final String? hint;
  final bool danger;
  final bool enabled;
  final bool isSeparator;
}

/// Dropdown menu: a Soft capsule button with a chevron that opens a squircle panel.
///
/// Spec: `design-system/catalog.json` › Menu, Menu Item, Menu Separator.
/// Built on Flutter's MenuAnchor, which already does the hard accessibility work:
/// arrow keys, Home/End, Enter/Space, Esc returns focus to the button, Tab closes,
/// the system back gesture closes it. Brew only gives it the skin:
/// panel `radius/md`, halo, 6 padding, float shadow; items 40 high at `radius/sm`;
/// keyboard focus is obsidian (halo → surface is below 3:1, so it can't be the focus cue).
///
/// ```dart
/// BrewMenu<String>(
///   label: 'Delivery',
///   selected: day,
///   onSelected: (v) => setState(() => day = v),
///   items: const [
///     BrewMenuItem(label: 'Standard', value: 'std', hint: 'Thu'),
///     BrewMenuItem(label: 'Express', value: 'exp', hint: 'Tomorrow'),
///     BrewMenuItem.separator(),
///     BrewMenuItem(label: 'Cancel order', value: 'cancel', danger: true),
///   ],
/// )
/// ```
class BrewMenu<T> extends StatelessWidget {
  const BrewMenu({
    super.key,
    required this.label,
    required this.items,
    required this.onSelected,
    this.selected,
  });

  final String label;
  final List<BrewMenuItem<T>> items;
  final T? selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    final current = items
        .where((i) => !i.isSeparator && i.value == selected)
        .map((i) => i.label)
        .firstOrNull;

    ButtonStyle itemStyle(bool danger) => ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(200, 40)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: t.spacingSm),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(t.radiusSm)),
      ),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      backgroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.focused)) return t.colorObsidian;
        if (s.contains(WidgetState.hovered)) return t.colorSurface;
        return Colors.transparent;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return t.colorInkDisabled;
        if (s.contains(WidgetState.focused)) return t.colorOnObsidian;
        return danger ? t.colorDangerInk : t.colorInk;
      }),
      textStyle: WidgetStatePropertyAll(text.labelLarge),
    );

    return MenuAnchor(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(t.colorHalo),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shadowColor: WidgetStatePropertyAll(t.shadowFloat.first.color),
        elevation: const WidgetStatePropertyAll(8),
        padding: WidgetStatePropertyAll(EdgeInsets.all(t.borderLg)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(t.radiusMd),
          ),
        ),
      ),
      menuChildren: [
        for (final item in items)
          if (item.isSeparator)
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: t.spacing2xs,
                horizontal: t.spacingMd,
              ),
              child: Container(height: t.borderSm, color: t.colorHairline),
            )
          else
            Semantics(
              selected: item.value == selected,
              inMutuallyExclusiveGroup: true,
              child: MenuItemButton(
                style: itemStyle(item.danger),
                onPressed: item.enabled
                    ? () => onSelected(item.value as T)
                    : null,
                leadingIcon: SizedBox(
                  width: t.iconMd,
                  child: item.value == selected
                      ? Icon(Icons.check, size: t.iconMd)
                      : null,
                ),
                trailingIcon: item.hint == null
                    ? null
                    : Text(
                        item.hint!,
                        style: text.bodyMedium!.copyWith(
                          color: t.colorInkMuted,
                        ),
                      ),
                child: Text(item.label),
              ),
            ),
      ],
      builder: (context, controller, _) => BrewButton(
        label: current == null ? label : '$label: $current',
        icon: Icons.expand_more,
        iconAlignment: IconAlignment.end,
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
