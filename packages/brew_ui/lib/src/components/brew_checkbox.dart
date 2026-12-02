import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';
import 'brew_selection_row.dart';

/// Pick any number of options. `value: null` is Mixed (a parent of a partial list).
///
/// Spec: `design-system/catalog.json` › Checkbox. A 20 squircle (`radius/xs`);
/// the check is drawn with `icon/stroke`. The whole row is the hit area.
///
/// Not for settings that apply instantly: use BrewToggle.
///
/// ```dart
/// BrewCheckbox(
///   label: 'Chocolatey',
///   value: chocolatey,
///   onChanged: (v) => setState(() => chocolatey = v!),
/// )
/// ```
class BrewCheckbox extends StatefulWidget {
  const BrewCheckbox({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
    this.description,
  });

  final bool? value;
  final String label;
  final String? description;
  final ValueChanged<bool>? onChanged;

  @override
  State<BrewCheckbox> createState() => _BrewCheckboxState();
}

class _BrewCheckboxState extends State<BrewCheckbox> {
  bool _focused = false;
  bool get _enabled => widget.onChanged != null;
  void _toggle() {
    if (_enabled) widget.onChanged!(widget.value != true);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final on = widget.value != false;
    final fill = !_enabled
        ? t.colorSurfaceDisabled
        : (on ? t.colorObsidian : t.colorHalo);
    final mark = _enabled ? t.colorOnObsidian : t.colorInkDisabled;
    final box = AnimatedContainer(
      duration: t.motionDurationFast,
      curve: t.motionEasing,
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(t.radiusXs),
        border: on || !_enabled
            ? null
            : Border.all(color: t.colorLineControl, width: t.borderSm),
      ),
      child: on
          ? CustomPaint(
              painter: _Mark(
                mixed: widget.value == null,
                color: mark,
                stroke: t.iconStroke,
              ),
            )
          : null,
    );
    return Semantics(
      checked: widget.value == true,
      mixed: widget.value == null,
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
          child: BrewSelectionRow(
            control: box,
            label: widget.label,
            description: widget.description,
            enabled: _enabled,
            focused: _focused,
            ringRadius: t.radiusXs,
          ),
        ),
      ),
    );
  }
}

class _Mark extends CustomPainter {
  _Mark({required this.mixed, required this.color, required this.stroke});
  final bool mixed;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = mixed
        ? (Path()
            ..moveTo(s.width * .3, s.height * .5)
            ..lineTo(s.width * .7, s.height * .5))
        : (Path()
            ..moveTo(s.width * .28, s.height * .52)
            ..lineTo(s.width * .44, s.height * .68)
            ..lineTo(s.width * .72, s.height * .34));
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_Mark old) =>
      old.mixed != mixed || old.color != color || old.stroke != stroke;
}

/// A labelled set of checkboxes: one question per group.
///
/// ```dart
/// BrewCheckboxGroup(
///   legend: 'Flavour notes',
///   helper: 'Pick as many as you like.',
///   children: [BrewCheckbox(...), BrewCheckbox(...)],
/// )
/// ```
class BrewCheckboxGroup extends StatelessWidget {
  const BrewCheckboxGroup({
    super.key,
    required this.legend,
    required this.children,
    this.helper,
    this.error,
  });

  final String legend;
  final String? helper;
  final String? error;
  final List<BrewCheckbox> children;

  @override
  Widget build(BuildContext context) => BrewFieldset(
    legend: legend,
    helper: helper,
    error: error,
    children: children,
  );
}
