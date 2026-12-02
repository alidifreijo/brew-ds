import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';
import 'brew_focus_ring.dart';

/// The quietest action: no container, label in ink, optional trailing arrow.
///
/// Spec: `design-system/catalog.json` › Text Button. For "View all", "Edit", "Remove"
/// inside lists and cards. Underline on hover; 48-high hit area; the arrow mirrors in RTL.
///
/// Not the main action of a screen: use BrewButton.
///
/// ```dart
/// BrewTextButton(
///   label: 'View all',
///   trailingIcon: Icons.arrow_forward,
///   onPressed: openShop,
/// )
/// ```
class BrewTextButton extends StatefulWidget {
  const BrewTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.danger = false,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Usually `Icons.arrow_forward`, which mirrors automatically in right-to-left languages.
  final IconData? trailingIcon;
  final bool danger;

  @override
  State<BrewTextButton> createState() => _BrewTextButtonState();
}

class _BrewTextButtonState extends State<BrewTextButton> {
  bool _hovered = false, _focused = false;
  bool get _enabled => widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ink = !_enabled
        ? t.colorInkDisabled
        : (widget.danger ? t.colorDangerInk : t.colorInk);
    final style = Theme.of(context).textTheme.labelLarge!.copyWith(
      color: ink,
      decoration: _hovered && _enabled
          ? TextDecoration.underline
          : TextDecoration.none,
      decorationColor: ink,
    );
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: t.sizeTapTarget),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: t.spacingXs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(widget.label, style: style)),
            if (widget.trailingIcon != null) ...[
              SizedBox(width: t.spacing2xs),
              Icon(
                widget.trailingIcon,
                size: t.iconSm,
                color: ink,
                applyTextScaling: true,
              ),
            ],
          ],
        ),
      ),
    );
    return Semantics(
      button: true,
      enabled: _enabled,
      focusable: _enabled,
      label: widget.label,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onPressed?.call(),
          ),
        },
        child: GestureDetector(
          onTap: widget.onPressed,
          child: BrewFocusRing(
            visible: _focused,
            radius: t.radiusFull,
            child: content,
          ),
        ),
      ),
    );
  }
}
