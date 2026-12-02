import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';

/// The signature piece: three concentric squircles.
///
/// Spec: `design-system/catalog.json` › Card (Figma page 🃏 Card).
///
/// Anatomy, outside in:
/// * **Frame**: halo, `radius/2xl`, padded by `border/lg`, float shadow.
/// * **Body**: surface, `radius/xl` (= 2xl − border/lg, so the curves stay concentric).
/// * **Media**: also `radius/xl` on all four corners, touching the frame with no gap.
///   Its bottom corners are rounded too, so the image reads as its own object
///   sitting on the surface (design change, Dec 2026).
/// * **Content**: `spacing/xl` padding and gap: optional title, the lede with a
///   `border/sm` hairline on the start side, and at most one action.
///
/// 360 wide by default; pass `width: null` to fill. With [onTap] the whole card is
/// one button and lifts on hover (web/desktop). Everything mirrors in RTL.
///
/// ```dart
/// BrewCard(
///   media: Image.network(url),
///   title: 'Ethiopia Guji',
///   lede: 'Peach, jasmine and black tea.',
///   action: BrewButton(label: 'Add to cart', onPressed: add),
/// )
/// ```
class BrewCard extends StatefulWidget {
  const BrewCard({
    super.key,
    this.media,
    this.title,
    this.lede,
    this.action,
    this.width = 360,
    this.onTap,
    this.mediaHeight = 200,
  });

  final Widget? media;
  final String? title;
  final String? lede;

  /// Usually one BrewButton.
  final Widget? action;

  /// Null fills the available width.
  final double? width;
  final double mediaHeight;
  final VoidCallback? onTap;

  @override
  State<BrewCard> createState() => _BrewCardState();
}

class _BrewCardState extends State<BrewCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    final lifted = _hovered && widget.onTap != null;
    Widget card = AnimatedContainer(
      duration: t.motionDurationBase,
      curve: t.motionEasing,
      width: widget.width,
      transform: Matrix4.translationValues(0, lifted ? -2 : 0, 0),
      padding: EdgeInsets.all(t.borderLg),
      decoration: BoxDecoration(
        color: t.colorHalo,
        borderRadius: BorderRadius.circular(t.radius2xl),
        boxShadow: lifted ? t.shadowLift + t.shadowFloat : t.shadowFloat,
      ),
      child: Container(
        // Body: surface at radius/xl. The media is a separate squircle on top of it.
        decoration: BoxDecoration(
          color: t.colorSurface,
          borderRadius: BorderRadius.circular(t.radiusXl),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.media != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(t.radiusXl),
                child: SizedBox(
                  height: widget.mediaHeight,
                  child: FittedBox(
                    fit: BoxFit.cover,
                    clipBehavior: Clip.hardEdge,
                    child: widget.media,
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.all(t.spacingXl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.title != null)
                    Text(widget.title!, style: text.titleLarge),
                  if (widget.title != null && widget.lede != null)
                    SizedBox(height: t.spacing2xs),
                  if (widget.lede != null)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(width: t.borderSm, color: t.colorHairline),
                          SizedBox(width: t.spacingSm),
                          Expanded(
                            child: Text(
                              widget.lede!,
                              style: text.bodyMedium!.copyWith(
                                color: t.colorInkMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (widget.action != null) ...[
                    SizedBox(height: t.spacingXl),
                    widget.action!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (widget.onTap != null) {
      card = MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(onTap: widget.onTap, child: card),
      );
    }
    return Semantics(container: true, label: widget.title, child: card);
  }
}
