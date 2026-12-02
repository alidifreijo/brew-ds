import 'package:brew_ui/brew_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../docs/catalog.g.dart';
import '../stories/shared.dart';

/// A plain Brew page: title, lede and content, centred at 880.
class BrewPage extends StatelessWidget {
  const BrewPage({
    super.key,
    required this.title,
    this.lede,
    required this.children,
  });
  final String title;
  final String? lede;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return SizedBox.expand(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          vertical: t.spacing3xl,
          horizontal: t.spacingXl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: text.displayLarge),
                if (lede != null) ...[
                  SizedBox(height: t.spacingXs),
                  Text(
                    lede!,
                    style: text.bodyLarge!.copyWith(color: t.colorInkMuted),
                  ),
                ],
                SizedBox(height: t.spacing2xl),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The front door. Written for anyone, not only designers and developers:
/// what Brew is, what it looks like in both brands, how it works, and where to start.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium!.copyWith(color: t.colorInkMuted);
    final h2 = text.titleLarge!.copyWith(fontWeight: FontWeight.w600);
    // Canvas behind, halo blocks on top: the same layering as the doc pages and Figma.
    return SizedBox.expand(
      child: ColoredBox(
        color: t.colorCanvas,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            vertical: t.spacing2xl,
            horizontal: t.spacingLg,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hero
                  Container(
                    padding: EdgeInsets.all(t.spacing3xl),
                    decoration: BoxDecoration(
                      color: t.colorHalo,
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LayoutBuilder(
                          builder: (context, c) => Text(
                            'Brew',
                            style: text.displayLarge!.copyWith(
                              fontSize: c.maxWidth > 700 ? 120 : 64,
                              height: 1,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        SizedBox(height: t.spacingLg),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: Text(
                            'One design system for two brands: Crema for coffee and Rooibos for tea. '
                            'Designed in Figma, built in Flutter, documented here, and always in sync.',
                            style: muted.copyWith(fontSize: 22, height: 1.4),
                          ),
                        ),
                        SizedBox(height: t.spacing2xl),
                        Wrap(
                          spacing: t.spacing2xl,
                          runSpacing: t.spacingLg,
                          children: [
                            _Stat('${brewCatalog.length}', 'components'),
                            const _Stat('2 × 2', 'brands × themes'),
                            const _Stat('3', 'languages, Arabic RTL'),
                            const _Stat('AA', 'WCAG 2.2, tested'),
                            const _Stat('1', 'source of truth: Figma'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: t.spacing3xl),
                  // One card, four looks
                  Text('Same component, four looks', style: h2),
                  SizedBox(height: t.spacing2xs),
                  Text(
                    'This is the real Flutter widget. Only the tokens change between brands and themes.',
                    style: muted,
                  ),
                  SizedBox(height: t.spacingLg),
                  const _FourLooks(),
                  SizedBox(height: t.spacing3xl),
                  // How it works
                  Text('How it works', style: h2),
                  SizedBox(height: t.spacing2xs),
                  Text(
                    'A change made once in Figma reaches the app and this book without anyone retyping it.',
                    style: muted,
                  ),
                  SizedBox(height: t.spacingLg),
                  const _Flow(),
                  SizedBox(height: t.spacing3xl),
                  // Start here
                  Text('Start here', style: h2),
                  SizedBox(height: t.spacingLg),
                  _starts(context),
                  SizedBox(height: t.spacing3xl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _starts(BuildContext context) {
    Widget card(IconData i, String title, String body, String path) =>
        _StartCard(icon: i, title: title, body: body, path: path);
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 900 ? 3 : (c.maxWidth >= 560 ? 2 : 1);
        final gap = context.brew.spacingSm;
        final w = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final x in [
              card(
                Icons.smart_button_outlined,
                'A component, end to end',
                'Button: what it is, how to use it, how to build it.',
                'components/actions/button/docs',
              ),
              card(
                Icons.storefront_outlined,
                'A real screen',
                'The shop, built only from Brew components.',
                'patterns/shop/shop',
              ),
              card(
                Icons.palette_outlined,
                'Colour',
                'Tokens, both brands, contrast checked.',
                'foundations/colour/colour',
              ),
              card(
                Icons.auto_awesome_outlined,
                'Principles',
                'The few ideas every decision comes from.',
                'foundations/principles/principles',
              ),
              card(
                Icons.handshake_outlined,
                'Working together',
                'How design and code stay in sync.',
                'how-we-work/working-together/working-together',
              ),
              card(
                Icons.rocket_launch_outlined,
                'Getting started',
                'Add Brew to an app in three steps.',
                'getting-started/getting-started',
              ),
            ])
              SizedBox(width: w, child: x),
          ],
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value, label;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: text.displayLarge!.copyWith(
            fontSize: 40,
            height: 1.1,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(label, style: text.bodySmall!.copyWith(color: t.colorInkMuted)),
      ],
    );
  }
}

/// The same product card in Crema and Rooibos, light and dark, side by side.
class _FourLooks extends StatelessWidget {
  const _FourLooks();

  @override
  Widget build(BuildContext context) {
    final gap = context.brew.spacingSm;
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 1000 ? 4 : (c.maxWidth >= 520 ? 2 : 1);
        final w = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final brand in BrewBrand.values)
              for (final mode in BrewThemeMode.values)
                SizedBox(
                  width: w,
                  child: Theme(
                    data: brewTheme(brand: brand, mode: mode),
                    child: Builder(
                      builder: (context) {
                        final t = context.brew;
                        String cap(String s) =>
                            s[0].toUpperCase() + s.substring(1);
                        return Container(
                          padding: EdgeInsets.all(t.spacingLg),
                          decoration: BoxDecoration(
                            color: t.colorCanvas,
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${cap(brand.name)} · ${cap(mode.name)}',
                                style: Theme.of(context).textTheme.bodySmall!
                                    .copyWith(color: t.colorInk),
                              ),
                              SizedBox(height: t.spacingSm),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: BrewCard(
                                  width: 260,
                                  media: const CoffeeMedia(
                                    width: 260,
                                    height: 120,
                                  ),
                                  mediaHeight: 120,
                                  title: brand == BrewBrand.crema
                                      ? 'Ethiopia Guji'
                                      : 'Rooibos Vanilla',
                                  lede: brand == BrewBrand.crema
                                      ? 'Peach, jasmine and black tea.'
                                      : 'Honeyed, smooth, caffeine-free.',
                                  action: BrewButton(
                                    label: 'Add to cart',
                                    variant: BrewButtonVariant.ink,
                                    onPressed: () {},
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

/// Figma → Export → Flutter → This book, as four connected steps.
class _Flow extends StatelessWidget {
  const _Flow();

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    const steps = [
      (
        Icons.draw_outlined,
        'Figma',
        'Designers change a colour, a spacing or a component.',
      ),
      (
        Icons.file_download_outlined,
        'Export',
        'One click turns it into tokens and a catalog.',
      ),
      (
        Icons.phone_iphone,
        'Flutter',
        'The app reads the same tokens. Tests check every brand.',
      ),
      (
        Icons.menu_book_outlined,
        'This book',
        'Updates itself on every merge. Nobody rewrites docs.',
      ),
    ];
    Widget step((IconData, String, String) s, int i) => Container(
      padding: EdgeInsets.all(t.spacingXl),
      decoration: BoxDecoration(
        color: t.colorHalo,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: t.colorSignal,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${i + 1}',
                  style: text.bodySmall!.copyWith(
                    color: t.colorOnObsidian,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Icon(s.$1, size: t.iconMd, color: t.colorInk),
            ],
          ),
          SizedBox(height: t.spacingLg),
          Text(s.$2, style: text.titleLarge),
          SizedBox(height: t.spacing2xs),
          Text(s.$3, style: text.bodyMedium!.copyWith(color: t.colorInkMuted)),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 900 ? 4 : (c.maxWidth >= 520 ? 2 : 1);
        final gap = t.spacingSm;
        final w = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < steps.length; i++)
              SizedBox(width: w, child: step(steps[i], i)),
          ],
        );
      },
    );
  }
}

class _StartCard extends StatelessWidget {
  const _StartCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.path,
  });
  final IconData icon;
  final String title, body, path;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return Semantics(
      link: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () =>
            launchUrl(Uri.parse('#/?path=$path'), webOnlyWindowName: '_self'),
        child: Container(
          padding: EdgeInsets.all(t.spacingXl),
          decoration: BoxDecoration(
            color: t.colorHalo,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: t.iconMd, color: t.colorInk),
              SizedBox(width: t.spacingSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.labelLarge),
                    SizedBox(height: t.spacing2xs),
                    Text(
                      body,
                      style: text.bodyMedium!.copyWith(color: t.colorInkMuted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward, size: t.iconSm, color: t.colorInkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class GettingStartedPage extends StatelessWidget {
  const GettingStartedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    Widget code(String c) => Container(
      padding: EdgeInsets.all(t.spacingXl),
      margin: EdgeInsets.only(bottom: t.spacingXl),
      decoration: BoxDecoration(
        color: t.colorObsidian,
        borderRadius: BorderRadius.circular(t.radiusXl),
      ),
      child: SelectableText(
        c,
        style: GoogleFonts.jetBrainsMono(
          fontSize: 13,
          height: 1.6,
          color: t.colorOnObsidian,
        ),
      ),
    );
    final text = Theme.of(context).textTheme;
    return BrewPage(
      title: 'Getting started',
      lede: 'Three steps to use Brew in a Flutter app.',
      children: [
        Text('1. Add the package', style: text.titleLarge),
        SizedBox(height: t.spacingSm),
        code("dependencies:\n  brew_ui:\n    path: ../../packages/brew_ui"),
        Text('2. Theme the app', style: text.titleLarge),
        SizedBox(height: t.spacingSm),
        code(
          "MaterialApp(\n  theme: brewTheme(brand: BrewBrand.crema, mode: BrewThemeMode.light),\n  darkTheme: brewTheme(brand: BrewBrand.crema, mode: BrewThemeMode.dark),\n)",
        ),
        Text('3. Use widgets and tokens', style: text.titleLarge),
        SizedBox(height: t.spacingSm),
        code(
          "BrewButton(label: 'Add to cart', onPressed: add)\n\n// Need a value? Read the token, never a hex:\nPadding(padding: EdgeInsets.all(context.brew.spacingXl))",
        ),
      ],
    );
  }
}

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    final all = brewCatalog.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final built = all.where((s) => s.status == 'built').length;
    return BrewPage(
      title: 'Catalog',
      lede:
          '$built of ${all.length} components are built in Flutter. Status comes from the catalog, updated on every merge.',
      children: [
        Wrap(
          spacing: t.spacingSm,
          runSpacing: t.spacingSm,
          children: [
            for (final s in all)
              SizedBox(
                width: 280,
                child: Container(
                  padding: EdgeInsets.all(t.spacingLg),
                  decoration: BoxDecoration(
                    color: t.colorSurface,
                    borderRadius: BorderRadius.circular(t.radiusLg),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(s.name, style: text.labelLarge)),
                          BrewChip(
                            label: s.status == 'built' ? 'Built' : 'Designed',
                            tone: s.status == 'built'
                                ? BrewChipTone.success
                                : BrewChipTone.warning,
                          ),
                        ],
                      ),
                      SizedBox(height: t.spacing2xs),
                      Text(
                        s.purpose?.split(RegExp(r'(?<=\.)\s')).first ?? '',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium!.copyWith(
                          color: t.colorInkMuted,
                        ),
                      ),
                      if (s.widget != null) ...[
                        SizedBox(height: t.spacingXs),
                        Text(
                          s.widget!,
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 12,
                            color: t.colorInkMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ── Foundations ───────────────────────────────────────────────────────────────

class ColourPage extends StatelessWidget {
  const ColourPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return BrewPage(
      title: 'Colour',
      lede: 'Theme roles, not paint. Components read these names; the brand and the theme decide the value. Switch them in the Brew controls.',
      children: [
        Wrap(
          spacing: t.spacingSm,
          runSpacing: t.spacingLg,
          children: [
            for (final e in t.colors.entries)
              SizedBox(
                width: 150,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: e.value,
                        borderRadius: BorderRadius.circular(t.radiusMd),
                        border: Border.all(
                          color: t.colorHairline,
                          width: t.borderSm,
                        ),
                      ),
                    ),
                    SizedBox(height: t.spacing2xs),
                    Text(e.key, style: text.labelLarge),
                    Text(
                      '#${e.value.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                      style: text.bodySmall!.copyWith(color: t.colorInkMuted),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class TypePage extends StatelessWidget {
  const TypePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    final styles = {
      'display': text.displayLarge!,
      'title': text.titleLarge!,
      'body': text.bodyLarge!,
      'lede': text.bodyMedium!,
      'label': text.labelLarge!,
      'caption': text.bodySmall!,
    };
    return BrewPage(
      title: 'Typography',
      lede: 'Display and title grow with the viewport; Arabic switches the font and drops the tracking.',
      children: [
        for (final e in styles.entries)
          Padding(
            padding: EdgeInsets.only(bottom: t.spacingXl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${e.key} · ${e.value.fontSize?.round()}/${((e.value.height ?? 1) * (e.value.fontSize ?? 0)).round()}',
                  style: text.bodySmall!.copyWith(color: t.colorInkMuted),
                ),
                Text('Slow mornings, served warm.', style: e.value),
              ],
            ),
          ),
      ],
    );
  }
}

class SpacingPage extends StatelessWidget {
  const SpacingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return BrewPage(
      title: 'Spacing',
      lede: 'T-shirt sizes. Brand layer: Rooibos is tighter than Crema.',
      children: [
        for (final e in t.spacing.entries)
          Padding(
            padding: EdgeInsets.only(bottom: t.spacingXs),
            child: Row(
              children: [
                SizedBox(width: 48, child: Text(e.key, style: text.labelLarge)),
                Container(
                  width: e.value * 4,
                  height: 16,
                  decoration: BoxDecoration(
                    color: t.colorSignal,
                    borderRadius: BorderRadius.circular(t.radiusXs),
                  ),
                ),
                SizedBox(width: t.spacingXs),
                Text(
                  '${e.value.round()}',
                  style: text.bodySmall!.copyWith(color: t.colorInkMuted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class RadiusPage extends StatelessWidget {
  const RadiusPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return BrewPage(
      title: 'Radius and shape',
      lede: 'The concentric rule: an inner radius is the outer radius minus the padding between them. That is why a Card is 2xl outside and xl inside.',
      children: [
        Wrap(
          spacing: t.spacingSm,
          runSpacing: t.spacingSm,
          children: [
            for (final e in t.radius.entries)
              Column(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: t.colorSurface,
                      borderRadius: BorderRadius.circular(e.value),
                      border: Border.all(
                        color: t.colorLineControl,
                        width: t.borderSm,
                      ),
                    ),
                  ),
                  SizedBox(height: t.spacing2xs),
                  Text(e.key, style: text.labelLarge),
                  Text(
                    e.value >= 999 ? 'full' : '${e.value.round()}',
                    style: text.bodySmall!.copyWith(color: t.colorInkMuted),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

// ── Shared building blocks for prose pages ───────────────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.body, this.icon});
  final String title, body;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.all(t.spacingXl),
      decoration: BoxDecoration(
        color: t.colorSurface,
        borderRadius: BorderRadius.circular(t.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: t.iconMd, color: t.colorInk),
            SizedBox(height: t.spacingSm),
          ],
          Text(title, style: text.labelLarge),
          SizedBox(height: t.spacing2xs),
          Text(body, style: text.bodyMedium!.copyWith(color: t.colorInkMuted)),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      top: context.brew.spacing2xl,
      bottom: context.brew.spacingSm,
    ),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}

/// Cards in as many columns as fit (each at least 260 wide), all the same width.
Widget _grid(BuildContext context, List<Widget> children) => LayoutBuilder(
  builder: (context, c) {
    final gap = context.brew.spacingSm;
    final cols = ((c.maxWidth + gap) / (260 + gap)).floor().clamp(1, 4);
    final w = (c.maxWidth - gap * (cols - 1)) / cols;
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final child in children) SizedBox(width: w, child: child),
      ],
    );
  },
);

class _Check extends StatelessWidget {
  const _Check(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return Padding(
      padding: EdgeInsets.only(bottom: t.spacingXs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: t.iconSm,
            color: t.colorSuccessInk,
          ),
          SizedBox(width: t.spacingXs),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}

// ── Foundations ──────────────────────────────────────────────────────────────

class PrinciplesPage extends StatelessWidget {
  const PrinciplesPage({super.key});
  @override
  Widget build(BuildContext context) => BrewPage(
    title: 'Principles',
    lede: 'Four decisions that every component follows. When in doubt, come back here.',
    children: [
      _grid(context, const [
        _Card(
          icon: Icons.self_improvement,
          title: 'Calm by default',
          body: 'Warm neutrals, one accent per brand, colour only where it means something. The coffee is the hero, not the interface.',
        ),
        _Card(
          icon: Icons.crop_square,
          title: 'Concentric squircles',
          body: 'Every nested shape follows inner radius = outer radius − padding. It is why Brew feels soft and precise at once.',
        ),
        _Card(
          icon: Icons.touch_app_outlined,
          title: '48 everywhere',
          body: 'Every target is at least 48 × 48 on every platform. Small is a style, never a smaller hit area.',
        ),
        _Card(
          icon: Icons.translate,
          title: 'Built for everyone',
          body: 'Two brands, light and dark, English, Spanish and Arabic (RTL), 200% text. Tested on every merge, not promised.',
        ),
      ]),
    ],
  );
}

class AccessibilityPage extends StatelessWidget {
  const AccessibilityPage({super.key});
  @override
  Widget build(BuildContext context) => BrewPage(
    title: 'Accessibility',
    lede: 'Not a review at the end: these rules are tests that run on every pull request.',
    children: const [
      _Heading('What CI checks'),
      _Check(
        'Text contrast 4.5:1 (AA) in both brands and both themes, from the tokens.',
      ),
      _Check('Every interactive element is at least 48 × 48 and has a label.'),
      _Check(
        'Keyboard: Tab reaches it, Enter or Space activates it, the focus ring shows.',
      ),
      _Check(
        'Screen readers hear the right role and state (checked, selected, adjustable).',
      ),
      _Check('Layout survives 200% text and Arabic (right to left).'),
      _Heading('What design checks'),
      _Check('Colour never carries meaning alone: add text or an icon.'),
      _Check('Labels stay visible; placeholders are examples, not labels.'),
      _Check('Errors say how to fix the problem.'),
      _Check('Motion respects "reduce motion".'),
    ],
  );
}

class ElevationPage extends StatelessWidget {
  const ElevationPage({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    Widget sample(String name, List<BoxShadow> s, String use) => Column(
      children: [
        Container(
          width: 160,
          height: 110,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: t.colorHalo,
            borderRadius: BorderRadius.circular(t.radiusXl),
            boxShadow: s,
          ),
          child: Text(name, style: text.labelLarge),
        ),
        SizedBox(height: t.spacingSm),
        SizedBox(
          width: 160,
          child: Text(
            use,
            textAlign: TextAlign.center,
            style: text.bodyMedium!.copyWith(color: t.colorInkMuted),
          ),
        ),
      ],
    );
    return BrewPage(
      title: 'Elevation',
      lede: 'Two shadows only. Warmer and denser in dark. Most things sit on the page and have none.',
      children: [
        Wrap(
          spacing: t.spacing3xl,
          runSpacing: t.spacingXl,
          children: [
            sample(
              'none',
              const [],
              'Lists, fields, the Top Bar: part of the page.',
            ),
            sample(
              'lift',
              t.shadowLift,
              'Hover on buttons and tappable cards.',
            ),
            sample(
              'float',
              t.shadowFloat,
              'Card, Tab Bar, menus, sheets: things above the page.',
            ),
          ],
        ),
      ],
    );
  }
}

class MotionPage extends StatefulWidget {
  const MotionPage({super.key});
  @override
  State<MotionPage> createState() => _MotionPageState();
}

class _MotionPageState extends State<MotionPage> {
  bool on = false;
  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    Widget lane(String name, Duration d) => Padding(
      padding: EdgeInsets.only(bottom: t.spacingSm),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$name · ${d.inMilliseconds} ms',
              style: text.labelLarge,
            ),
          ),
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: t.colorSurface,
                borderRadius: BorderRadius.circular(t.radiusFull),
              ),
              child: AnimatedAlign(
                duration: d,
                curve: t.motionEasing,
                alignment: on
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: t.colorObsidian,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return BrewPage(
      title: 'Motion',
      lede: 'Motion answers an action and shows what changed. Rooibos moves faster than Crema: switch the brand and press play.',
      children: [
        BrewButton(
          label: on ? 'Back' : 'Play',
          icon: Icons.play_arrow,
          variant: BrewButtonVariant.ink,
          onPressed: () => setState(() => on = !on),
        ),
        SizedBox(height: t.spacingXl),
        lane('fast', t.motionDurationFast),
        lane('base', t.motionDurationBase),
        lane('slow', t.motionDurationSlow),
        const _Heading('Rules'),
        const _Check(
          'Fast for small things (hover, toggles); base for things that move across the screen.',
        ),
        const _Check(
          'One easing for the whole system, so everything feels related.',
        ),
        const _Check(
          'With "reduce motion" on, change state without travelling.',
        ),
      ],
    );
  }
}

// ── How we work ──────────────────────────────────────────────────────────────

class ContributingPage extends StatelessWidget {
  const ContributingPage({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    final steps = [
      (
        'Figma',
        'Change a variable or a component. Write the description: it becomes the docs.',
      ),
      (
        'Export',
        'Brew Token Exporter plugin → a zip with tokens and the catalog.',
      ),
      (
        'Pull request',
        'merge_figma_export.py, generated Dart, one PR with a Conventional Commit title.',
      ),
      (
        'Checks',
        'Tokens resolve in 36 combinations; Flutter analyze, golden and accessibility tests.',
      ),
      (
        'Review',
        'Design reviews this Widgetbook; a developer reviews the code. Squash and merge.',
      ),
    ];
    return BrewPage(
      title: 'Contributing',
      lede: 'One loop for every change, from a colour to a new component.',
      children: [
        for (final (i, s) in steps.indexed)
          Padding(
            padding: EdgeInsets.only(bottom: t.spacingSm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: t.colorObsidian,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: text.labelLarge!.copyWith(color: t.colorOnObsidian),
                  ),
                ),
                SizedBox(width: t.spacingSm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.$1, style: text.labelLarge),
                      Text(
                        s.$2,
                        style: text.bodyMedium!.copyWith(
                          color: t.colorInkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const _Heading('Definition of done for a component'),
        const _Check(
          'Figma: variants, description, link to code, used in a screen.',
        ),
        const _Check(
          'Code: only tokens, dartdoc with an example, Semantics and keyboard.',
        ),
        const _Check(
          'Tests: goldens in 4 brand × theme combos, accessibility guidelines, RTL.',
        ),
        const _Check(
          'Widgetbook: Docs and Playground; tips for designers and developers.',
        ),
        const _Check('CHANGELOG entry and catalog marked built.'),
      ],
    );
  }
}

class WorkingTogetherPage extends StatelessWidget {
  const WorkingTogetherPage({super.key});
  @override
  Widget build(BuildContext context) => BrewPage(
    title: 'Working together',
    lede:
        'Small habits that save a review round. Collected while building Brew.',
    children: [
      const _Heading('For designers'),
      _grid(context, const [
        _Card(
          icon: Icons.label_outline,
          title: 'Name like the code',
          body: 'Component, property and variant names in Figma are the widget and parameter names. "Variant=Ink" becomes variant: BrewButtonVariant.ink.',
        ),
        _Card(
          icon: Icons.data_object,
          title: 'Variables, never hex',
          body: 'If a value has no variable, it is a question for the system, not a one-off. Ask for a token.',
        ),
        _Card(
          icon: Icons.layers_outlined,
          title: 'Variants vs states',
          body: 'Variants are choices (Soft, Ink). States come from interaction (hover, focus, disabled). Only variants become parameters.',
        ),
        _Card(
          icon: Icons.description_outlined,
          title: 'Descriptions are docs',
          body: 'The component description in Figma is the purpose on this page. Write it for someone who has never seen the screen.',
        ),
        _Card(
          icon: Icons.translate,
          title: 'Design one RTL and one 200%',
          body: 'One Arabic frame and one large-text frame per flow catch most layout bugs before code.',
        ),
        _Card(
          icon: Icons.visibility_outlined,
          title: 'Review here, not in screenshots',
          body: 'This book is the real widget. Check it in both brands, dark and Arabic before approving.',
        ),
      ]),
      const _Heading('For developers'),
      _grid(context, const [
        _Card(
          icon: Icons.palette_outlined,
          title: 'context.brew, always',
          body: 'Read every colour, size and duration from the tokens. A hex or a magic number is a bug the next rebrand will find.',
        ),
        _Card(
          icon: Icons.widgets_outlined,
          title: 'Compose, do not fork',
          body: 'Missing something? Use slots (leading, trailing, media) or open a component request. Do not copy a Brew widget into the product.',
        ),
        _Card(
          icon: Icons.accessibility_new,
          title: 'Semantics with the widget',
          body: 'Label, role, state and keyboard are part of the component, written and tested with it.',
        ),
        _Card(
          icon: Icons.image_outlined,
          title: 'Goldens are the contract',
          body: 'A changed golden is a design change: attach the before/after to the PR and ask design.',
        ),
        _Card(
          icon: Icons.layers_clear_outlined,
          title: 'Use platform primitives',
          body: 'Overlays build on MenuAnchor, showModalBottomSheet and showDialog. Brew adds the skin, not the focus logic.',
        ),
        _Card(
          icon: Icons.menu_book_outlined,
          title: 'Document as you build',
          body: 'Write the ```dart example in the dartdoc: it becomes the Code section here, so it is never out of date.',
        ),
      ]),
    ],
  );
}
