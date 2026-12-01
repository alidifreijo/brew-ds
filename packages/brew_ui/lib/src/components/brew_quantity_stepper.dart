import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';
import 'brew_focus_ring.dart';
import 'brew_icon_button.dart' show BrewIconButtonSize;

/// How many bags go in the cart.
///
/// Spec: `design-system/catalog.json` › Quantity Stepper. A capsule with − and +
/// segments (each a full 48 square) and the value in the middle. − is disabled at
/// [min] (to remove an item, use a "Remove" BrewTextButton, never 0).
/// One focus ring on the whole capsule; arrow keys change the value; screen readers
/// treat it as one adjustable control and hear the new value. Segments swap in RTL.
///
/// ```dart
/// BrewQuantityStepper(
///   label: 'Bags',
///   value: qty,
///   onChanged: (v) => setState(() => qty = v),
/// )
/// ```
class BrewQuantityStepper extends StatefulWidget {
  const BrewQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 20,
    this.size = BrewIconButtonSize.large,
    this.label = 'Quantity',
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int>? onChanged;
  final BrewIconButtonSize size;

  /// What is being counted, for screen readers ("Bags").
  final String label;

  @override
  State<BrewQuantityStepper> createState() => _BrewQuantityStepperState();
}

class _BrewQuantityStepperState extends State<BrewQuantityStepper> {
  bool _focused = false;
  bool get _enabled => widget.onChanged != null;

  void _set(int v) {
    if (!_enabled || v < widget.min || v > widget.max || v == widget.value) {
      return;
    }
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      HapticFeedback.selectionClick();
    }
    widget.onChanged!(v);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final side = widget.size == BrewIconButtonSize.large
        ? t.sizeTapTarget
        : t.sizeTapTarget - t.spacingXs;
    final canDown = _enabled && widget.value > widget.min;
    final canUp = _enabled && widget.value < widget.max;

    Widget segment(IconData icon, bool on, int step) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: on ? () => _set(widget.value + step) : null,
      child: MouseRegion(
        cursor: on ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: SizedBox.square(
          dimension: side,
          child: Icon(
            icon,
            size: t.iconMd,
            color: on ? t.colorInk : t.colorInkDisabled,
          ),
        ),
      ),
    );

    final capsule = Container(
      height: side,
      decoration: BoxDecoration(
        color: _enabled ? t.colorHalo : t.colorSurfaceDisabled,
        borderRadius: BorderRadius.circular(t.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          segment(Icons.remove, canDown, -1),
          ConstrainedBox(
            constraints: BoxConstraints(minWidth: t.spacingXl),
            child: Text(
              '${widget.value}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge!
                  .copyWith(color: _enabled ? t.colorInk : t.colorInkDisabled),
            ),
          ),
          segment(Icons.add, canUp, 1),
        ],
      ),
    );

    return Semantics(
      label: widget.label,
      value: '${widget.value}',
      increasedValue: canUp ? '${widget.value + 1}' : null,
      decreasedValue: canDown ? '${widget.value - 1}' : null,
      onIncrease: canUp ? () => _set(widget.value + 1) : null,
      onDecrease: canDown ? () => _set(widget.value - 1) : null,
      enabled: _enabled,
      focusable: _enabled,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: _enabled,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowUp): _Step(1),
          SingleActivator(LogicalKeyboardKey.arrowRight): _Step(1),
          SingleActivator(LogicalKeyboardKey.arrowDown): _Step(-1),
          SingleActivator(LogicalKeyboardKey.arrowLeft): _Step(-1),
        },
        actions: {
          _Step: CallbackAction<_Step>(
            onInvoke: (s) => _set(widget.value + s.by),
          ),
        },
        child: MediaQuery.withNoTextScaling(
          child: BrewFocusRing(
            visible: _focused,
            radius: t.radiusFull,
            child: capsule,
          ),
        ),
      ),
    );
  }
}

class _Step extends Intent {
  const _Step(this.by);
  final int by;
}
