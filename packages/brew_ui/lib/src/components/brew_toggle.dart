import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';
import 'brew_focus_ring.dart';

/// An on/off setting that applies instantly.
///
/// Spec: `design-system/catalog.json` › Toggle.
/// - A 48 × 28 capsule track; the knob travels 20. Off: `line-control` track. On: `obsidian` track.
/// - Always labelled; optional description. The whole row is the hit area, at least `size/tap-target` high.
/// - Text grows and wraps with the system text size; the switch keeps its size.
/// - Right-to-left: the switch sits on the left and On slides left.
///
/// Not for choices that need a Save button: use Checkbox.
///
/// ```dart
/// BrewToggle(
///   label: 'Roast-day reminders',
///   description: 'A message the day we roast your coffee',
///   value: reminders,
///   onChanged: (v) => setState(() => reminders = v),
/// )
/// ```
class BrewToggle extends StatefulWidget {
  const BrewToggle({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
    this.description,
  });

  final bool value;

  /// What the setting controls, e.g. "Roast-day reminders".
  final String label;
  final String? description;

  /// Null makes the toggle disabled.
  final ValueChanged<bool>? onChanged;

  @override
  State<BrewToggle> createState() => _BrewToggleState();
}

class _BrewToggleState extends State<BrewToggle> {
  bool _focused = false;

  bool get _enabled => widget.onChanged != null;
  void _toggle() {
    if (_enabled) widget.onChanged!(!widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    const trackW = 48.0, trackH = 28.0; // the switch's own geometry, from Figma
    final pad = t.spacing3xs * 2; // 4: room around the knob
    final knob = trackH - 2 * pad; // 20, so it travels 48 − 8 − 20 = 20

    final track = _enabled
        ? (widget.value ? t.colorObsidian : t.colorLineControl)
        : t.colorSurfaceDisabled;
    final knobColor = _enabled ? t.colorHalo : t.colorInkDisabled;
    final ink = _enabled ? t.colorInk : t.colorInkDisabled;

    final toggle = MediaQuery.withNoTextScaling(
      child: AnimatedContainer(
        duration: t.motionDurationFast,
        curve: t.motionEasing,
        width: trackW,
        height: trackH,
        padding: EdgeInsets.all(pad),
        decoration: BoxDecoration(
          color: track,
          borderRadius: BorderRadius.circular(t.radiusFull),
        ),
        child: AnimatedAlign(
          duration: t.motionDurationFast,
          curve: t.motionEasing,
          alignment: widget.value
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Container(
            width: knob,
            height: knob,
            decoration: BoxDecoration(
              color: knobColor,
              shape: BoxShape.circle,
              boxShadow: _enabled ? t.shadowLift : const [],
            ),
          ),
        ),
      ),
    );

    return Semantics(
      toggled: widget.value,
      enabled: _enabled,
      focusable: _enabled,
      label: widget.label,
      hint: widget.description,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _toggle(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _enabled ? _toggle : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: t.sizeTapTarget),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.label,
                        style: text.bodyLarge?.copyWith(color: ink),
                      ),
                      if (widget.description != null)
                        Text(
                          widget.description!,
                          style: text.bodyMedium?.copyWith(
                            color: _enabled
                                ? t.colorInkMuted
                                : t.colorInkDisabled,
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: t.spacingMd),
                BrewFocusRing(
                  visible: _focused,
                  radius: t.radiusFull,
                  child: toggle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
