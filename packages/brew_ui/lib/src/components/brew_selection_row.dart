import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';
import 'brew_focus_ring.dart';

/// Shared layout for Checkbox and Radio: control on the start side, label and
/// optional description after it, the whole row tappable and at least 48 high.
/// In right-to-left languages the control moves to the right on its own.
class BrewSelectionRow extends StatelessWidget {
  const BrewSelectionRow({
    super.key,
    required this.control,
    required this.label,
    required this.enabled,
    required this.focused,
    required this.ringRadius,
    this.description,
  });

  final Widget control;
  final String label;
  final String? description;
  final bool enabled;
  final bool focused;
  final double ringRadius;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: t.sizeTapTarget),
      child: Row(
        children: [
          MediaQuery.withNoTextScaling(
            child: BrewFocusRing(
              visible: focused,
              radius: ringRadius,
              child: control,
            ),
          ),
          SizedBox(width: t.spacingSm),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: text.labelLarge!.copyWith(
                    color: enabled ? t.colorInk : t.colorInkDisabled,
                  ),
                ),
                if (description != null)
                  Text(
                    description!,
                    style: text.bodyMedium!.copyWith(
                      color: enabled ? t.colorInkMuted : t.colorInkDisabled,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Legend, helper, options and an error under the list: shared by Checkbox Group and Radio Group.
class BrewFieldset extends StatelessWidget {
  const BrewFieldset({
    super.key,
    required this.legend,
    required this.children,
    this.helper,
    this.error,
  });

  final String legend;
  final String? helper;
  final String? error;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: legend,
      hint: error ?? helper,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Text(
              legend,
              style: text.labelLarge!.copyWith(color: t.colorInk),
            ),
          ),
          if (helper != null)
            ExcludeSemantics(
              child: Text(
                helper!,
                style: text.bodyMedium!.copyWith(color: t.colorInkMuted),
              ),
            ),
          SizedBox(height: t.spacing2xs),
          ...children,
          if (error != null) ...[
            SizedBox(height: t.spacing2xs),
            ExcludeSemantics(child: BrewErrorMessage(error!)),
          ],
        ],
      ),
    );
  }
}

/// An error message with a dot, so colour is never the only signal.
class BrewErrorMessage extends StatelessWidget {
  const BrewErrorMessage(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: t.spacingXs - t.spacing3xs),
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: t.colorDangerInk,
              shape: BoxShape.circle,
            ),
          ),
        ),
        SizedBox(width: t.spacingXs),
        Expanded(
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(color: t.colorDangerInk),
          ),
        ),
      ],
    );
  }
}
