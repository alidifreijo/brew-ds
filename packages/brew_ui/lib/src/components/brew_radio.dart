import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';
import 'brew_selection_row.dart';

/// Pick exactly one option from a short list (two to six).
///
/// Spec: `design-system/catalog.json` › Radio. A 20 circle; On is obsidian with an
/// 8px dot. Inside a [BrewRadioGroup], arrow keys move the choice.
///
/// Not for more than 5–6 options: use Menu.
///
/// ```dart
/// BrewRadio<String>(
///   value: 'espresso',
///   label: 'Espresso',
///   description: 'Fine, for espresso machines',
/// )
/// ```
class BrewRadio<T> extends StatefulWidget {
  const BrewRadio({
    super.key,
    required this.value,
    required this.label,
    this.description,
    this.groupValue,
    this.onChanged,
    this.enabled = true,
  });

  final T value;
  final String label;
  final String? description;

  /// Taken from the surrounding [BrewRadioGroup] when null.
  final T? groupValue;
  final ValueChanged<T>? onChanged;
  final bool enabled;

  @override
  State<BrewRadio<T>> createState() => _BrewRadioState<T>();
}

class _BrewRadioState<T> extends State<BrewRadio<T>> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final scope = _RadioScope.of<T>(context);
    final group = widget.groupValue ?? scope?.value;
    final onChanged = widget.onChanged ?? scope?.onChanged;
    final enabled = widget.enabled && onChanged != null;
    final on = group == widget.value;
    final fill = !enabled
        ? t.colorSurfaceDisabled
        : (on ? t.colorObsidian : t.colorHalo);
    final circle = AnimatedContainer(
      duration: t.motionDurationFast,
      curve: t.motionEasing,
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: on || !enabled
            ? null
            : Border.all(color: t.colorLineControl, width: t.borderSm),
      ),
      child: on
          ? Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: enabled ? t.colorOnObsidian : t.colorInkDisabled,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
    void select() {
      if (enabled) onChanged(widget.value);
    }

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      enabled: enabled,
      focusable: enabled,
      label: widget.label,
      hint: widget.description,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => select(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? select : null,
          child: BrewSelectionRow(
            control: circle,
            label: widget.label,
            description: widget.description,
            enabled: enabled,
            focused: _focused,
            ringRadius: 10,
          ),
        ),
      ),
    );
  }
}

/// One question, one answer. Children read [value] and [onChanged] from the group;
/// arrow keys move the choice to the next or previous option.
///
/// ```dart
/// BrewRadioGroup<String>(
///   legend: 'Grind',
///   value: grind,
///   onChanged: (v) => setState(() => grind = v),
///   children: const [
///     BrewRadio(value: 'espresso', label: 'Espresso'),
///     BrewRadio(value: 'filter', label: 'Filter'),
///   ],
/// )
/// ```
class BrewRadioGroup<T> extends StatelessWidget {
  const BrewRadioGroup({
    super.key,
    required this.legend,
    required this.value,
    required this.onChanged,
    required this.children,
    this.helper,
    this.error,
  });

  final String legend;
  final String? helper;
  final String? error;
  final T? value;
  final ValueChanged<T>? onChanged;
  final List<BrewRadio<T>> children;

  void _move(int step) {
    if (onChanged == null || children.isEmpty) return;
    final values = children
        .where((c) => c.enabled)
        .map((c) => c.value)
        .toList();
    final i = values.indexOf(value as T);
    onChanged!(
      values[((i < 0 ? 0 : i + step) % values.length + values.length) %
          values.length],
    );
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return _RadioScope<T>(
      value: value,
      onChanged: onChanged,
      child: Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowDown): _NextIntent(1),
          SingleActivator(LogicalKeyboardKey.arrowUp): _NextIntent(-1),
          SingleActivator(LogicalKeyboardKey.arrowRight): _NextIntent(
            1,
            horizontal: true,
          ),
          SingleActivator(LogicalKeyboardKey.arrowLeft): _NextIntent(
            -1,
            horizontal: true,
          ),
        },
        child: Actions(
          actions: {
            _NextIntent: CallbackAction<_NextIntent>(
              onInvoke: (i) => _move(i.horizontal && rtl ? -i.step : i.step),
            ),
          },
          child: BrewFieldset(
            legend: legend,
            helper: helper,
            error: error,
            children: children,
          ),
        ),
      ),
    );
  }
}

class _NextIntent extends Intent {
  const _NextIntent(this.step, {this.horizontal = false});
  final int step;
  final bool horizontal;
}

class _RadioScope<T> extends InheritedWidget {
  const _RadioScope({
    required this.value,
    required this.onChanged,
    required super.child,
  });
  final T? value;
  final ValueChanged<T>? onChanged;

  static _RadioScope<T>? of<T>(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RadioScope<T>>();

  @override
  bool updateShouldNotify(_RadioScope<T> old) =>
      old.value != value || old.onChanged != onChanged;
}
