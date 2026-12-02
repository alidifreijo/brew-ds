import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';
import '../tokens/brew_tokens.g.dart';
import 'brew_button.dart' show BrewButtonVariant;
import 'brew_focus_ring.dart';

/// Large is 48 (the only size on touch). Small is 40, for desktop toolbars.
enum BrewIconButtonSize { large, small }

/// Icon-only capsule button for compact actions: favourite, cart, close, filter.
///
/// Spec: `design-system/catalog.json` › Icon Button.
/// - Same variants as [BrewButtonVariant]. Soft by default, Ink once per view.
/// - [label] is required: it is not drawn; it becomes the screen-reader name and,
///   on Android and the web, the tooltip.
/// - The icon is `icon/md` and does not grow with text size; the hit area stays fixed.
///
/// Not for actions people would not recognise from the icon alone: use BrewButton.
///
/// ```dart
/// BrewIconButton(
///   icon: Icons.favorite_outline,
///   label: 'Save to favourites',
///   onPressed: save,
/// )
/// ```
class BrewIconButton extends StatefulWidget {
  const BrewIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.variant = BrewButtonVariant.soft,
    this.size = BrewIconButtonSize.large,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final BrewButtonVariant variant;
  final BrewIconButtonSize size;

  @override
  State<BrewIconButton> createState() => _BrewIconButtonState();
}

class _BrewIconButtonState extends State<BrewIconButton> {
  bool _hovered = false, _pressed = false, _focused = false;
  bool get _enabled => widget.onPressed != null;

  (Color, Color, Color?) _colors(BrewTokens t) {
    if (!_enabled) return (t.colorSurfaceDisabled, t.colorInkDisabled, null);
    return switch (widget.variant) {
      BrewButtonVariant.soft => (t.colorHalo, t.colorInk, null),
      BrewButtonVariant.ink => (t.colorObsidian, t.colorOnObsidian, null),
      BrewButtonVariant.ghost => (
        Colors.transparent,
        t.colorInk,
        t.colorLineControl,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final platform = Theme.of(context).platform;
    final side = widget.size == BrewIconButtonSize.large
        ? t.sizeTapTarget
        : t.sizeTapTarget - t.spacingXs;
    final (fill, ink, border) = _colors(t);
    final shown = _pressed && fill != Colors.transparent
        ? Color.alphaBlend(ink.withValues(alpha: t.opacityPressed), fill)
        : fill;
    final lifted = _hovered && _enabled && !_pressed;

    Widget button = AnimatedContainer(
      duration: t.motionDurationFast,
      curve: t.motionEasing,
      width: side,
      height: side,
      transform: Matrix4.translationValues(0, lifted ? -1 : 0, 0),
      decoration: BoxDecoration(
        color: shown,
        shape: BoxShape.circle,
        border: border == null
            ? null
            : Border.all(color: border, width: t.borderSm),
        boxShadow: lifted ? t.shadowLift : const [],
      ),
      child: Icon(widget.icon, size: t.iconMd, color: ink),
    );

    button = BrewFocusRing(visible: _focused, radius: side / 2, child: button);

    // Tooltip on Android and web; iOS relies on the screen-reader name only.
    if (platform != TargetPlatform.iOS && platform != TargetPlatform.macOS) {
      button = Tooltip(
        message: widget.label,
        excludeFromSemantics: true,
        child: button,
      );
    }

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
          onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
          onTap: _enabled
              ? () {
                  if (widget.variant == BrewButtonVariant.ink &&
                      platform == TargetPlatform.iOS) {
                    HapticFeedback.lightImpact();
                  }
                  widget.onPressed!();
                }
              : null,
          child: button,
        ),
      ),
    );
  }
}
