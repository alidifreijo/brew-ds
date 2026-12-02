import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';
import 'brew_focus_ring.dart';
import 'brew_selection_row.dart' show BrewErrorMessage;

/// A text field with the button's shape: halo fill, capsule, 1px `line-control` border.
///
/// Spec: `design-system/catalog.json` › Field.
/// - Hover: border `ink-muted`. Focus: `ink` border plus the focus ring.
/// - Error: `danger-ink` border and a message with a dot, linked for screen readers.
/// - Label and message align with the input text (`spacing/xl`). Text starts on the
///   start side, so it right-aligns in Arabic. Grows with the system text size.
///
/// Not for picking from a fixed set: use Menu or BrewRadio.
///
/// ```dart
/// BrewTextField(
///   label: 'Postcode',
///   helper: 'Five digits.',
///   keyboardType: TextInputType.number,
///   onChanged: (v) => postcode = v,
/// )
/// ```
class BrewTextField extends StatefulWidget {
  const BrewTextField({
    super.key,
    required this.label,
    this.hint,
    this.helper,
    this.errorText,
    this.enabled = true,
    this.controller,
    this.onChanged,
    this.keyboardType,
  });

  final String label;
  final String? hint;
  final String? helper;

  /// Shown instead of [helper] when not null.
  final String? errorText;
  final bool enabled;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;

  @override
  State<BrewTextField> createState() => _BrewTextFieldState();
}

class _BrewTextFieldState extends State<BrewTextField> {
  final _focus = FocusNode();
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    final error = widget.errorText != null;
    final enabled = widget.enabled;
    final focused = _focus.hasFocus;

    final Color border;
    final double width;
    if (!enabled) {
      (border, width) = (t.colorSurfaceDisabled, t.borderSm);
    } else if (error) {
      (border, width) = (t.colorDangerInk, t.borderMd);
    } else if (focused) {
      (border, width) = (t.colorInk, t.borderSm);
    } else if (_hovered) {
      (border, width) = (t.colorInkMuted, t.borderSm);
    } else {
      (border, width) = (t.colorLineControl, t.borderSm);
    }
    OutlineInputBorder outline() => OutlineInputBorder(
      borderRadius: BorderRadius.circular(t.radiusFull),
      borderSide: BorderSide(color: border, width: width),
    );

    final field = MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: BrewFocusRing(
        visible: focused,
        radius: t.radiusFull,
        child: TextField(
          focusNode: _focus,
          controller: widget.controller,
          onChanged: widget.onChanged,
          enabled: enabled,
          keyboardType: widget.keyboardType,
          style: text.bodyLarge!.copyWith(
            color: enabled ? t.colorInk : t.colorInkDisabled,
          ),
          cursorColor: t.colorInk,
          // Force the body line height on every platform (web otherwise uses the
          // font's own metrics), so the field is exactly size/tap-target high.
          strutStyle: StrutStyle(
            fontSize: text.bodyLarge!.fontSize,
            height: text.bodyLarge!.height,
            forceStrutHeight: true,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: text.bodyLarge!.copyWith(color: t.colorInkMuted),
            filled: true,
            fillColor: enabled ? t.colorHalo : t.colorSurfaceDisabled,
            isDense: true,
            constraints: BoxConstraints(minHeight: t.sizeTapTarget),
            contentPadding: EdgeInsets.symmetric(
              horizontal: t.spacingXl,
              vertical: t.spacingSm,
            ),
            border: outline(),
            enabledBorder: outline(),
            focusedBorder: outline(),
            disabledBorder: outline(),
            semanticCounterText: '',
          ),
        ),
      ),
    );

    final message = widget.errorText ?? widget.helper;
    // The label and the message are read with the field itself, so the
    // accessible node is exactly the input, not the whole column.
    final labelled = Semantics(
      label: widget.label,
      hint: message,
      child: field,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: t.spacingXl,
            bottom: t.spacing2xs,
          ),
          child: ExcludeSemantics(
            child: Text(
              widget.label,
              style: text.labelLarge!.copyWith(
                color: enabled ? t.colorInk : t.colorInkDisabled,
              ),
            ),
          ),
        ),
        labelled,
        if (message != null)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: t.spacingXl,
              top: t.spacingXs,
            ),
            child: ExcludeSemantics(
              child: error
                  ? BrewErrorMessage(message)
                  : Text(
                      message,
                      style: text.bodyMedium!.copyWith(color: t.colorInkMuted),
                    ),
            ),
          ),
      ],
    );
  }
}
