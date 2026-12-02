import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';

/// Soft is neutral; Ink highlights one chip; the four status tones are always a
/// `*-soft` fill with `*-ink` text.
enum BrewChipTone { soft, ink, danger, warning, success, info }

/// A capsule label for status or category. Never an action.
///
/// Spec: `design-system/catalog.json` › Chip. Height hugs the text (24 at 100%).
/// The optional dot is decoration; the words carry the meaning.
///
/// Not for actions: use BrewButton.
///
/// ```dart
/// BrewChip(label: 'New roast', tone: BrewChipTone.soft, dot: true)
/// ```
class BrewChip extends StatelessWidget {
  const BrewChip({
    super.key,
    required this.label,
    this.tone = BrewChipTone.soft,
    this.dot = false,
  });

  final String label;
  final BrewChipTone tone;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final (fill, ink) = switch (tone) {
      BrewChipTone.soft => (t.colorSurface, t.colorInkMuted),
      BrewChipTone.ink => (t.colorObsidian, t.colorOnObsidian),
      BrewChipTone.danger => (t.colorDangerSoft, t.colorDangerInk),
      BrewChipTone.warning => (t.colorWarningSoft, t.colorWarningInk),
      BrewChipTone.success => (t.colorSuccessSoft, t.colorSuccessInk),
      BrewChipTone.info => (t.colorInfoSoft, t.colorInfoInk),
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 24),
      padding: EdgeInsets.symmetric(
        horizontal: t.spacingMd - t.spacing3xs,
        vertical: t.spacing3xs,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(t.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            ExcludeSemantics(
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: t.colorSignal,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SizedBox(width: t.spacingXs - t.spacing3xs),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall!
                  .copyWith(color: ink),
            ),
          ),
        ],
      ),
    );
  }
}
