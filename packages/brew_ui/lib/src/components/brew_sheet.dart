import 'package:material_ui/material_ui.dart';

import '../theme/brew_theme.dart';
import '../tokens/brew_tokens.g.dart';
import 'brew_icon_button.dart';

/// The mobile surface for a short, focused task without leaving the page.
///
/// Spec: `design-system/catalog.json` › Bottom Sheet. Top corners `radius/lg`, a handle,
/// title + optional subtitle, Close, a Content slot that scrolls, and a Footer slot
/// that stays (one Ink button, full width). At most 90% of the screen.
/// Opening, focus trapping, Esc, back and returning focus come from Flutter's modal
/// route; Brew provides the skin (halo fill) and the scrim (`color/ink` at `opacity/scrim`).
///
/// Use [BrewSheet.show]: it picks a sheet on mobile and tablet and a [BrewDialog] on desktop.
///
/// ```dart
/// BrewSheet.show(
///   context,
///   title: 'Grind',
///   subtitle: 'Ethiopia Guji, 250 g',
///   content: grindOptions,
///   footer: BrewButton(label: 'Add to cart', variant: BrewButtonVariant.ink, onPressed: add),
/// );
/// ```
class BrewSheet extends StatelessWidget {
  const BrewSheet({
    super.key,
    required this.title,
    required this.content,
    this.subtitle,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final Widget content;
  final Widget? footer;

  /// One call, the right surface for the screen: Dialog on desktop, Sheet below it.
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Widget content,
    String? subtitle,
    Widget? footer,
  }) {
    final desktop =
        BrewViewport.forWidth(MediaQuery.sizeOf(context).width).name ==
        'desktop';
    return desktop
        ? showBrewDialog<T>(
            context,
            title: title,
            subtitle: subtitle,
            content: content,
            footer: footer,
          )
        : showBrewSheet<T>(
            context,
            title: title,
            subtitle: subtitle,
            content: content,
            footer: footer,
          );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    final radius = Radius.circular(t.radiusLg);
    return Container(
      decoration: BoxDecoration(
        color: t.colorHalo,
        borderRadius: BorderRadius.vertical(top: radius),
        boxShadow: t.shadowFloat,
      ),
      padding: EdgeInsets.fromLTRB(
        t.spacingXl,
        t.spacingXs,
        t.spacingXl,
        t.spacingXl,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: t.colorLineControl,
                  borderRadius: BorderRadius.circular(t.radiusFull),
                ),
              ),
            ),
            SizedBox(height: t.spacingSm),
            _Header(title: title, subtitle: subtitle),
            SizedBox(height: t.spacingLg),
            Flexible(
              child: SingleChildScrollView(
                child: DefaultTextStyle(
                  style: text.bodyLarge!.copyWith(color: t.colorInk),
                  child: content,
                ),
              ),
            ),
            if (footer != null) ...[SizedBox(height: t.spacingXl), footer!],
          ],
        ),
      ),
    );
  }
}

/// The desktop version of the sheet: built like the Card, centred, at most 480 wide.
/// Footer aligns to the end (Ghost cancel, then the one Ink action).
///
/// ```dart
/// BrewSheet.show(context, title: 'Pause subscription?', content: …)
/// // On desktop this opens a BrewDialog.
/// ```
class BrewDialog extends StatelessWidget {
  const BrewDialog({
    super.key,
    required this.title,
    required this.content,
    this.subtitle,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final Widget content;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Container(
        padding: EdgeInsets.all(t.borderLg),
        decoration: BoxDecoration(
          color: t.colorHalo,
          borderRadius: BorderRadius.circular(t.radius2xl),
          boxShadow: t.shadowFloat,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(t.radiusXl),
          child: Container(
            color: t.colorSurface,
            padding: EdgeInsets.all(t.spacingXl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(title: title, subtitle: subtitle),
                SizedBox(height: t.spacingLg),
                Flexible(
                  child: SingleChildScrollView(
                    child: DefaultTextStyle(
                      style: Theme.of(context).textTheme.bodyLarge!
                          .copyWith(color: t.colorInk),
                      child: content,
                    ),
                  ),
                ),
                if (footer != null) ...[
                  SizedBox(height: t.spacingXl),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: footer!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: text.titleLarge),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: text.bodyMedium!.copyWith(color: t.colorInkMuted),
                ),
            ],
          ),
        ),
        BrewIconButton(
          icon: Icons.close,
          label: 'Close',
          size: BrewIconButtonSize.small,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}

Color _scrim(BuildContext context) {
  final t = context.brew;
  return t.colorInk.withValues(alpha: t.opacityScrim);
}

/// Opens a [BrewSheet] from the bottom. Swipe down, tap the scrim, Close or back to dismiss.
Future<T?> showBrewSheet<T>(
  BuildContext context, {
  required String title,
  required Widget content,
  String? subtitle,
  Widget? footer,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: _scrim(context),
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
    ),
    builder: (_) => BrewSheet(
      title: title,
      subtitle: subtitle,
      content: content,
      footer: footer,
    ),
  );
}

/// Opens a [BrewDialog] in the centre. Esc or the scrim closes it; focus is trapped inside.
Future<T?> showBrewDialog<T>(
  BuildContext context, {
  required String title,
  required Widget content,
  String? subtitle,
  Widget? footer,
}) {
  return showDialog<T>(
    context: context,
    barrierColor: _scrim(context),
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      child: BrewDialog(
        title: title,
        subtitle: subtitle,
        content: content,
        footer: footer,
      ),
    ),
  );
}
