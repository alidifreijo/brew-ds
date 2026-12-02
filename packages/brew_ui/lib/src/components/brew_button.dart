import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';
import '../tokens/brew_tokens.g.dart';
import 'brew_focus_ring.dart';

/// Soft is the default. Ink is the main action: at most one per view.
/// Ghost is for tertiary actions.
enum BrewButtonVariant { soft, ink, ghost }

/// The main action shape: a capsule at least `size/tap-target` high.
///
/// Spec: `design-system/catalog.json` › Button (Figma node 5:102).
/// - Hover: rises 1px and takes the lift shadow.
/// - Pressed: the fill darkens by `opacity/pressed` (no ripple, like iOS).
/// - Focus: a 2px gap (`focus/gap`), then a 2px ring in `color/focus-ring`.
/// - Disabled (`onPressed: null`): solid `surface-disabled` + `ink-disabled`, never opacity.
/// - Height hugs the text, so it grows with the system text size.
/// - Icon: `icon` + `iconAlignment` (Figma: Icon position = None · Start · End).
///   Start and end are logical sides, so the icon moves with the text in right-to-left.
///
/// Not for moving to another page: use Nav Link or a text link.
///
/// ```dart
/// BrewButton(
///   label: 'Add to cart',
///   variant: BrewButtonVariant.ink,
///   onPressed: addToCart,
/// )
/// ```
class BrewButton extends StatefulWidget {
  const BrewButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = BrewButtonVariant.soft,
    this.danger = false,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.loading = false,
  });

  /// Verb first, sentence case: "Add to cart", not "CART".
  final String label;

  /// Null makes the button disabled. Better still: keep it enabled and say what is missing.
  final VoidCallback? onPressed;
  final BrewButtonVariant variant;

  /// Destructive actions. Always with a clear verb ("Delete address").
  final bool danger;

  /// Optional icon, `icon/md`. Null = Icon position None in Figma.
  final IconData? icon;

  /// Which side the icon sits on: start (Figma default) or end (arrows, chevrons).
  /// Logical sides: in Arabic, start is the right.
  final IconAlignment iconAlignment;

  /// Shows progress and ignores taps, but keeps the label for screen readers.
  final bool loading;

  @override
  State<BrewButton> createState() => _BrewButtonState();
}

class _BrewButtonState extends State<BrewButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  void _activate() {
    if (!_enabled) return;
    if (widget.variant == BrewButtonVariant.ink &&
        Theme.of(context).platform == TargetPlatform.iOS) {
      HapticFeedback.lightImpact(); // catalog › platforms › ios
    }
    widget.onPressed!();
  }

  /// Fill, label colour and border for the current variant, tone and state.
  (Color fill, Color ink, Color? border) _colors(BrewTokens t) {
    if (!_enabled && !widget.loading) {
      return (t.colorSurfaceDisabled, t.colorInkDisabled, null);
    }
    return switch ((widget.variant, widget.danger)) {
      (BrewButtonVariant.soft, false) => (t.colorHalo, t.colorInk, null),
      (BrewButtonVariant.soft, true) => (
        t.colorDangerSoft,
        t.colorDangerInk,
        null,
      ),
      (BrewButtonVariant.ink, false) => (
        t.colorObsidian,
        t.colorOnObsidian,
        null,
      ),
      (BrewButtonVariant.ink, true) => (t.colorDangerInk, t.colorHalo, null),
      (BrewButtonVariant.ghost, false) => (
        Colors.transparent,
        t.colorInk,
        t.colorLineControl,
      ),
      (BrewButtonVariant.ghost, true) => (
        Colors.transparent,
        t.colorDangerInk,
        t.colorDangerInk,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final (fill, ink, border) = _colors(t);
    final label = Theme.of(context).textTheme.labelLarge!.copyWith(color: ink);
    // Pressed: darken the fill with the label colour at opacity/pressed.
    final shownFill = _pressed && fill != Colors.transparent
        ? Color.alphaBlend(ink.withValues(alpha: t.opacityPressed), fill)
        : fill;
    final lifted = _hovered && _enabled && !_pressed;

    // While loading, the spinner takes the start side and the icon steps aside.
    final showIcon = widget.icon != null && !widget.loading;
    final icon = Icon(
      widget.icon,
      size: t.iconMd,
      color: ink,
      applyTextScaling: true,
    );
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.loading)
          Padding(
            padding: EdgeInsetsDirectional.only(end: t.spacingXs),
            child: SizedBox.square(
              dimension: t.iconSm,
              child: CircularProgressIndicator(
                strokeWidth: t.iconStroke,
                color: ink,
              ),
            ),
          ),
        if (showIcon && widget.iconAlignment == IconAlignment.start) ...[
          icon,
          SizedBox(width: t.spacing2xs),
        ],
        Flexible(
          child: Text(widget.label, style: label, textAlign: TextAlign.center),
        ),
        if (showIcon && widget.iconAlignment == IconAlignment.end) ...[
          SizedBox(width: t.spacing2xs),
          icon,
        ],
      ],
    );

    final shape = AnimatedContainer(
      duration: t.motionDurationFast,
      curve: t.motionEasing,
      transform: Matrix4.translationValues(0, lifted ? -1 : 0, 0),
      constraints: BoxConstraints(
        minHeight: t.sizeTapTarget,
        minWidth: t.sizeTapTarget,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: t.spacingXl,
        vertical: t.spacingSm,
      ),
      decoration: BoxDecoration(
        color: shownFill,
        borderRadius: BorderRadius.circular(t.radiusFull),
        border: border == null
            ? null
            : Border.all(color: border, width: t.borderSm),
        boxShadow: lifted ? t.shadowLift : const [],
      ),
      // Hug the content, but centre it when the minimum size is larger.
      child: Align(widthFactor: 1, heightFactor: 1, child: content),
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      focusable: _enabled,
      label: widget.loading ? '${widget.label}, loading' : widget.label,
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
            onInvoke: (_) => _activate(),
          ),
        },
        child: GestureDetector(
          onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
          onTap: _enabled ? _activate : null,
          child: BrewFocusRing(
            visible: _focused,
            radius: t.radiusFull,
            child: shape,
          ),
        ),
      ),
    );
  }
}
