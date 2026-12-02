import 'package:brew_ui/brew_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'catalog.g.dart';
import 'doc_spec.dart';

/// One example on a doc page: a live widget and a caption (Sigma's variant cards).
class DocExample {
  const DocExample(this.name, this.child, {this.caption});
  final String name;
  final String? caption;
  final Widget child;
}

/// A do / don't pair, shown side by side (Vibe's visual pairs).
class DocPair {
  const DocPair({
    required this.doText,
    required this.doExample,
    required this.dontText,
    required this.dontExample,
  });
  final String doText, dontText;
  final Widget doExample, dontExample;
}

/// The Brew component page, built like the Figma doc page so both always look alike:
///
/// Overview, then three groups of block sections:
/// 1 · What it is (variants and states, anatomy and behaviour),
/// 2 · How to use it (do and don't, accessibility, RTL, platforms),
/// 3 · How to build it (tokens, Figma → Flutter, edge cases, code).
///
/// Each section is a halo squircle with a title and a hairline; each row has a label
/// on the start side and a surface "stage" on the end side, with halo cards inside.
/// What comes from Figma (catalog.json, component-docs.json) and from the code
/// (dartdoc) fills in by itself; the hand-written parts are optional.
class BrewDocPage extends StatelessWidget {
  const BrewDocPage({
    super.key,
    required this.component,
    required this.hero,
    this.philosophy = const [],
    this.anatomy,
    this.anatomyParts = const [],
    this.variants = const [],
    this.states = const [],
    this.pairs = const [],
    this.accessibility = const [],
    this.inContext,
    this.related = const [],
    this.designerTips = const [],
    this.devTips = const [],
  });

  /// Name in the catalog ("Button").
  final String component;
  final Widget hero;
  final List<String> philosophy;
  final Widget? anatomy;
  final List<(String, String)> anatomyParts;
  final List<DocExample> variants, states;
  final List<DocPair> pairs;
  final List<String> accessibility;
  final Widget? inContext;
  final List<String> related;

  /// Practical tips, split by who needs them. Shown side by side.
  final List<String> designerTips, devTips;

  DocSpec get spec => brewCatalog[component]!;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final s = spec;
    return SizedBox.expand(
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
                _Overview(spec: s, hero: hero),
                const _GroupHeading(
                  '1 · What it is',
                  'Variants and states, anatomy and behaviour',
                ),
                _Section(
                  title: 'Variants & states',
                  rows: [
                    if (variants.isNotEmpty)
                      _Row(
                        'Variants',
                        'One look per job.',
                        _Examples(variants),
                      ),
                    if (states.isNotEmpty)
                      _Row(
                        'States',
                        'What changes, and why.',
                        _Examples(states),
                      ),
                    _Row(
                      'Brands and themes',
                      'Same component, four looks. Only the tokens change.',
                      _Brands(hero),
                    ),
                  ],
                ),
                _Section(
                  title: 'Anatomy & behaviour',
                  rows: [
                    if (anatomy != null)
                      _Row(
                        'Anatomy',
                        'Numbers match the layers in Figma.',
                        _Anatomy(anatomy!, anatomyParts),
                      ),
                    if (philosophy.isNotEmpty)
                      _Row(
                        'Why it works this way',
                        null,
                        _Philosophy(philosophy),
                      ),
                    _Row(
                      'Text scaling',
                      s.textScaling,
                      _TextScaling(anatomy ?? hero),
                    ),
                  ],
                ),
                const _GroupHeading(
                  '2 · How to use it',
                  'Do and don’t, accessibility, RTL, platforms',
                ),
                _Section(
                  title: 'Usage & accessibility',
                  rows: [
                    if (pairs.isNotEmpty || s.notFor != null)
                      _Row(
                        'Do and don’t',
                        'Every rule in one place, each with the picture that proves it.',
                        _Pairs(pairs, notFor: s.notFor),
                      ),
                    if (accessibility.isNotEmpty)
                      _Row(
                        'Accessibility',
                        'WCAG 2.2 AA. Each tile is a test in code.',
                        _A11yTiles(accessibility),
                      ),
                    _Row(
                      'RTL',
                      'Think start and end, never left and right. Flutter flips it for free.',
                      _Rtl(anatomy ?? hero),
                    ),
                    if (s.ios != null ||
                        s.android != null ||
                        s.web != null ||
                        s.brand != null)
                      _Row(
                        'Platforms',
                        'Same component; each platform keeps its own feel.',
                        _Table([
                          if (s.ios != null) ('iOS', s.ios!),
                          if (s.android != null) ('Android', s.android!),
                          if (s.web != null) ('Web', s.web!),
                          if (s.brand != null) ('Crema · Rooibos', s.brand!),
                        ]),
                      ),
                    if (designerTips.isNotEmpty || devTips.isNotEmpty)
                      _Row(
                        'Tips',
                        'Small things that save a review round.',
                        _Tips(designerTips, devTips),
                      ),
                    if (inContext != null)
                      _Row(
                        'In context',
                        'How it sits on a real screen.',
                        _Centered(height: 520, child: inContext!),
                      ),
                  ],
                ),
                const _GroupHeading(
                  '3 · How to build it',
                  'Tokens, Figma → Flutter, edge cases, code',
                ),
                _Section(
                  title: 'Handoff',
                  rows: [
                    if (s.tokens.isNotEmpty)
                      _Row(
                        'Tokens',
                        'Every token it reads. Change one in Figma and every place follows.',
                        _TokenTable(s),
                      ),
                    if (s.figmaMap.isNotEmpty)
                      _Row(
                        'Figma → Flutter',
                        'Each Figma property becomes one parameter. Same names, same defaults.',
                        _MapList(s.figmaMap),
                      ),
                    if (s.edgeCases.isNotEmpty)
                      _Row(
                        'Edge cases',
                        'What happens at the limits.',
                        _Cards(s.edgeCases),
                      ),
                    if (s.inCode.isNotEmpty)
                      _Row(
                        'In code',
                        'What Flutter gives you, and what to wire.',
                        _Cards(s.inCode),
                      ),
                    if (s.snippet != null)
                      _Row('Code', 'Copy, paste, rename.', _Code(s.snippet!)),
                    _Row(
                      'Related and links',
                      'Where to go next.',
                      _Links(spec: s, related: related),
                    ),
                  ],
                ),
                SizedBox(height: t.spacingXl),
                Center(
                  child: Text(
                    'Brew design system · Figma is the source of truth, Flutter follows',
                    style: _Ty.of(context).caption,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Type ──────────────────────────────────────────────────────────────────────

/// The few text styles the doc page uses, all derived from Brew's type tokens.
class _Ty {
  _Ty._(
    this.title,
    this.section,
    this.row,
    this.body,
    this.muted,
    this.caption,
    this.label,
    this.mono,
  );

  factory _Ty.of(BuildContext context) {
    final t = context.brew;
    final x = Theme.of(context).textTheme;
    final body = x.bodyMedium!;
    final muted = body.copyWith(color: t.colorInkMuted);
    return _Ty._(
      x.displayLarge!,
      x.titleLarge!.copyWith(fontWeight: FontWeight.w600),
      x.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
      body,
      muted,
      x.bodySmall!.copyWith(color: t.colorInkMuted),
      x.labelLarge!,
      // JetBrains Mono, as in the Figma doc pages.
      GoogleFonts.jetBrainsMono(fontSize: 13, height: 1.6, color: t.colorInk),
    );
  }

  final TextStyle title, section, row, body, muted, caption, label, mono;
}

// ── Page structure ────────────────────────────────────────────────────────────

/// "1 · What it is": the three groups of the Figma doc page.
class _GroupHeading extends StatelessWidget {
  const _GroupHeading(this.title, this.subtitle);
  final String title, subtitle;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    return Padding(
      padding: EdgeInsets.only(top: t.spacing3xl, bottom: t.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: ty.title.copyWith(fontSize: 32)),
          ),
          SizedBox(height: t.spacing2xs),
          Text(subtitle, style: ty.muted),
        ],
      ),
    );
  }
}

/// A block section: halo squircle, title, a full-width hairline, then rows.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.rows});
  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return Container(
      margin: EdgeInsets.only(bottom: t.spacingXl),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.colorHalo,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              t.spacing3xl,
              t.spacing2xl,
              t.spacing3xl,
              t.spacing2xl,
            ),
            child: Semantics(
              header: true,
              child: Text(title, style: _Ty.of(context).section),
            ),
          ),
          Divider(height: 1, thickness: 1, color: t.colorHairline),
          Padding(
            padding: EdgeInsets.fromLTRB(
              t.spacing3xl,
              t.spacingXl,
              t.spacing3xl,
              t.spacing3xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) SizedBox(height: t.spacing2xl),
                  rows[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Label on the start side, the surface stage on the end side; stacked when narrow.
class _Row extends StatelessWidget {
  const _Row(this.label, this.description, this.child);
  final String label;
  final String? description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: ty.row),
        if (description != null) ...[
          SizedBox(height: t.spacingXs),
          Text(description!, style: ty.caption),
        ],
      ],
    );
    final stage = Container(
      padding: EdgeInsets.all(t.spacingXl),
      decoration: BoxDecoration(
        color: t.colorSurface,
        borderRadius: BorderRadius.circular(28),
      ),
      child: child,
    );
    return LayoutBuilder(
      builder: (context, c) => c.maxWidth >= 760
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 240, child: head),
                SizedBox(width: t.spacing2xl),
                Expanded(child: stage),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                head,
                SizedBox(height: t.spacingSm),
                stage,
              ],
            ),
    );
  }
}

/// A halo card inside a stage (the Figma "card").
class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding});
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return Container(
      padding: padding ?? EdgeInsets.all(t.spacingLg),
      decoration: BoxDecoration(
        color: t.colorHalo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}

/// Lays out children in 1, 2 or 3 equal columns depending on the room.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.children,
    this.maxColumns = 2,
    this.minWidth = 260,
  });
  final List<Widget> children;
  final int maxColumns;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return LayoutBuilder(
      builder: (context, c) {
        var cols = (c.maxWidth / minWidth).floor().clamp(1, maxColumns);
        final w = (c.maxWidth - t.spacingSm * (cols - 1)) / cols;
        return Wrap(
          spacing: t.spacingSm,
          runSpacing: t.spacingSm,
          children: [for (final ch in children) SizedBox(width: w, child: ch)],
        );
      },
    );
  }
}

/// A live widget centred in a box, scaled down if it does not fit.
class _Centered extends StatelessWidget {
  const _Centered({required this.child, this.height = 120});
  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Center(
      child: FittedBox(fit: BoxFit.scaleDown, child: child),
    ),
  );
}

// ── Overview ──────────────────────────────────────────────────────────────────

class _Overview extends StatelessWidget {
  const _Overview({required this.spec, required this.hero});
  final DocSpec spec;
  final Widget hero;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    final purpose = spec.purpose?.split(RegExp(r'(?<=\.)\s')).first;
    final level = spec.level == null
        ? null
        : spec.level![0].toUpperCase() + spec.level!.substring(1);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.colorHalo,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top bar: wordmark and where it lives.
          Padding(
            padding: EdgeInsets.fromLTRB(
              t.spacing3xl,
              t.spacingXl,
              t.spacing3xl,
              0,
            ),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: t.colorObsidian,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                SizedBox(width: t.spacingXs),
                Text('Brew', style: ty.row),
                const Spacer(),
                if (level != null) Text('Component · $level', style: ty.muted),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              t.spacing3xl,
              t.spacing3xl,
              t.spacing3xl,
              t.spacing2xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, c) => Text(
                    spec.name,
                    style: ty.title.copyWith(
                      fontSize: c.maxWidth > 700 ? 96 : 56,
                      height: 1.05,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (purpose != null) ...[
                  SizedBox(height: t.spacingLg),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Text(
                      purpose,
                      style: ty.muted.copyWith(fontSize: 22, height: 1.4),
                    ),
                  ),
                ],
                SizedBox(height: t.spacingXl),
                Wrap(
                  spacing: t.spacingXs,
                  runSpacing: t.spacingXs,
                  children: [
                    const _Pill('Component'),
                    _Pill(
                      spec.status == 'built' ? 'Built in Flutter' : 'Designed',
                      dot: spec.status == 'built'
                          ? t.colorSuccessInk
                          : t.colorWarningInk,
                    ),
                    if (spec.widget != null) _Pill(spec.widget!),
                    if (spec.figmaUrl != null)
                      _Pill(
                        'Open in Figma ↗',
                        onTap: () => launchUrl(Uri.parse(spec.figmaUrl!)),
                      ),
                  ],
                ),
                SizedBox(height: t.spacingLg),
                Wrap(
                  spacing: t.spacingXl,
                  runSpacing: t.spacing2xs,
                  children: [
                    Text('brew_ui $brewUiVersion', style: ty.caption),
                    Text('Owner: Design system team', style: ty.caption),
                    if (spec.notFor != null)
                      Text('Not for: ${spec.notFor}', style: ty.caption),
                  ],
                ),
                if (spec.useFor.isNotEmpty || spec.useElse.isNotEmpty) ...[
                  SizedBox(height: t.spacing2xl),
                  _Grid(
                    maxColumns: 2,
                    minWidth: 300,
                    children: [
                      _UseCard('Use it for', t.colorSuccessInk, spec.useFor),
                      _UseCard(
                        'Use something else for',
                        t.colorDangerInk,
                        spec.useElse,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // "Copy me": the default, big and alone.
          Padding(
            padding: EdgeInsets.fromLTRB(
              t.spacingXl,
              0,
              t.spacingXl,
              t.spacingXl,
            ),
            child: Container(
              padding: EdgeInsets.all(t.spacing3xl),
              decoration: BoxDecoration(
                color: t.colorSurface,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Column(
                children: [
                  _Centered(height: 240, child: hero),
                  SizedBox(height: t.spacingSm),
                  Text('The default to start from.', style: ty.caption),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Outlined capsule like the Figma chips row.
class _Pill extends StatelessWidget {
  const _Pill(this.label, {this.dot, this.onTap});
  final String label;
  final Color? dot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final pill = Container(
      padding: EdgeInsets.symmetric(
        horizontal: t.spacingMd,
        vertical: t.spacingXs,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: t.colorLineControl, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot != null) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            SizedBox(width: t.spacingXs),
          ],
          Text(label, style: _Ty.of(context).label),
        ],
      ),
    );
    if (onTap == null) return pill;
    return Semantics(
      link: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: pill,
      ),
    );
  }
}

class _UseCard extends StatelessWidget {
  const _UseCard(this.title, this.dot, this.items);
  final String title;
  final Color dot;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    return Container(
      padding: EdgeInsets.all(t.spacingXl),
      decoration: BoxDecoration(
        color: t.colorSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
              SizedBox(width: t.spacingXs),
              Text(title, style: ty.row),
            ],
          ),
          SizedBox(height: t.spacingSm),
          for (final i in items)
            Padding(
              padding: EdgeInsets.only(bottom: t.spacingXs),
              child: Text(i, style: ty.muted),
            ),
        ],
      ),
    );
  }
}

// ── 1 · What it is ────────────────────────────────────────────────────────────

/// Examples as in Figma: the live widget, its name underneath. No card around it.
class _Examples extends StatelessWidget {
  const _Examples(this.examples);
  final List<DocExample> examples;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    return Wrap(
      spacing: t.spacing2xl,
      runSpacing: t.spacingXl,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        for (final e in examples)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(fit: BoxFit.scaleDown, child: e.child),
                SizedBox(height: t.spacingSm),
                Text(e.name, style: ty.caption.copyWith(color: t.colorInk)),
                if (e.caption != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 200),
                    child: Text(
                      e.caption!,
                      style: ty.caption,
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The same widget in the four brand × theme combinations, live.
class _Brands extends StatelessWidget {
  const _Brands(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return _Grid(
      maxColumns: 2,
      minWidth: 260,
      children: [
        for (final brand in BrewBrand.values)
          for (final mode in BrewThemeMode.values)
            Theme(
              data: brewTheme(brand: brand, mode: mode),
              child: Builder(
                builder: (context) {
                  final b = context.brew;
                  final name =
                      '${brand.name[0].toUpperCase()}${brand.name.substring(1)} · '
                      '${mode.name[0].toUpperCase()}${mode.name.substring(1)}';
                  return Container(
                    padding: EdgeInsets.all(t.spacingLg),
                    decoration: BoxDecoration(
                      color: b.colorCanvas,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: Theme.of(context).textTheme.bodySmall!
                              .copyWith(color: b.colorInk),
                        ),
                        SizedBox(height: t.spacingSm),
                        _Centered(height: 140, child: child),
                      ],
                    ),
                  );
                },
              ),
            ),
      ],
    );
  }
}

class _Philosophy extends StatelessWidget {
  const _Philosophy(this.beliefs);
  final List<String> beliefs;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    return Container(
      padding: EdgeInsets.all(t.spacing2xl),
      decoration: BoxDecoration(
        color: t.colorObsidian,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            beliefs.first,
            style: ty.section.copyWith(color: t.colorOnObsidian),
          ),
          for (final b in beliefs.skip(1)) ...[
            SizedBox(height: t.spacingXs),
            Text(
              b,
              style: ty.body.copyWith(
                color: t.colorOnObsidian.withValues(alpha: .8),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Anatomy extends StatelessWidget {
  const _Anatomy(this.example, this.parts);
  final Widget example;
  final List<(String, String)> parts;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final legend = _Card(
          padding: EdgeInsets.all(t.spacingXl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < parts.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i == parts.length - 1 ? 0 : t.spacingMd,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Marker(i + 1),
                      SizedBox(width: t.spacingSm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(parts[i].$1, style: ty.label),
                            Text(parts[i].$2, style: ty.caption),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
        final specimen = _Centered(
          height: 220,
          child: Transform.scale(scale: 1.4, child: example),
        );
        if (c.maxWidth < 640) {
          return Column(
            children: [
              specimen,
              SizedBox(height: t.spacingLg),
              legend,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: specimen),
            SizedBox(width: t.spacingXl),
            SizedBox(width: 340, child: legend),
          ],
        );
      },
    );
  }
}

class _Marker extends StatelessWidget {
  const _Marker(this.n);
  final int n;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: t.colorSignal,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$n',
        style: _Ty.of(context).caption
            .copyWith(color: t.colorOnObsidian, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// The same widget at 100% and 200% system text, live.
class _TextScaling extends StatelessWidget {
  const _TextScaling(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    Widget at(double scale, String label) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: _Centered(height: scale > 1 ? 180 : 120, child: child),
        ),
        SizedBox(height: t.spacingXs),
        Text(label, style: ty.caption),
      ],
    );
    return _Grid(
      maxColumns: 2,
      minWidth: 260,
      children: [at(1, '100%'), at(2, '200% · it grows, nothing clips')],
    );
  }
}

// ── 2 · How to use it ─────────────────────────────────────────────────────────

class _Pairs extends StatelessWidget {
  const _Pairs(this.pairs, {this.notFor});
  final List<DocPair> pairs;
  final String? notFor;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in pairs) ...[
          _Grid(
            maxColumns: 2,
            minWidth: 260,
            children: [
              _Verdict(good: true, text: p.doText, example: p.doExample),
              _Verdict(good: false, text: p.dontText, example: p.dontExample),
            ],
          ),
          SizedBox(height: t.spacingSm),
        ],
        if (notFor != null)
          _Card(
            child: Row(
              children: [
                Icon(Icons.block, size: t.iconMd, color: t.colorInkMuted),
                SizedBox(width: t.spacingSm),
                Expanded(
                  child: Text('Not for: $notFor', style: _Ty.of(context).muted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Verdict extends StatelessWidget {
  const _Verdict({
    required this.good,
    required this.text,
    required this.example,
  });
  final bool good;
  final String text;
  final Widget example;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    return _Card(
      padding: EdgeInsets.all(t.spacingSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: t.colorSurface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: _Centered(height: 140, child: example),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              t.spacingXs,
              t.spacingSm,
              t.spacingXs,
              t.spacingXs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: good ? t.colorSuccessInk : t.colorDangerInk,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: t.spacingXs),
                    Text(good ? 'Do' : 'Don’t', style: ty.label),
                  ],
                ),
                SizedBox(height: t.spacing2xs),
                Text(text, style: ty.muted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Accessibility as tiles with a picture, like Figma.
class _A11yTiles extends StatelessWidget {
  const _A11yTiles(this.items);
  final List<String> items;

  static IconData _icon(String s) {
    final l = s.toLowerCase();
    if (l.contains('screen reader') || l.contains('announc')) {
      return Icons.record_voice_over_outlined;
    }
    if (l.contains('keyboard') || l.contains('tab ')) {
      return Icons.keyboard_outlined;
    }
    if (l.contains('target') || l.contains('48')) {
      return Icons.touch_app_outlined;
    }
    if (l.contains('contrast') || l.contains('aa')) {
      return Icons.contrast;
    }
    if (l.contains('colour') || l.contains('color')) {
      return Icons.palette_outlined;
    }
    if (l.contains('motion')) {
      return Icons.motion_photos_off_outlined;
    }
    return Icons.accessibility_new;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    return _Grid(
      maxColumns: 2,
      minWidth: 260,
      children: [
        for (final a in items)
          _Card(
            padding: EdgeInsets.all(t.spacingSm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 96,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: t.colorSurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(_icon(a), size: 36, color: t.colorInk),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    t.spacingXs,
                    t.spacingSm,
                    t.spacingXs,
                    t.spacingXs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.contains(':') ? a.split(':').first : a,
                        style: ty.label,
                      ),
                      if (a.contains(':')) ...[
                        SizedBox(height: t.spacing2xs),
                        Text(
                          _capitalise(a.split(':').skip(1).join(':').trim()),
                          style: ty.muted,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

String _capitalise(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// The same widget left-to-right and right-to-left, live.
class _Rtl extends StatelessWidget {
  const _Rtl(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    Widget side(TextDirection dir, String label) => _Card(
      child: Column(
        children: [
          Directionality(
            textDirection: dir,
            child: _Centered(height: 120, child: child),
          ),
          SizedBox(height: t.spacingXs),
          Text(label, style: ty.caption),
        ],
      ),
    );
    return _Grid(
      maxColumns: 2,
      minWidth: 260,
      children: [
        side(TextDirection.ltr, 'Left to right · start is on the left'),
        side(TextDirection.rtl, 'Right to left · start is on the right'),
      ],
    );
  }
}

/// A two-column table with hairlines, on a halo card.
class _Table extends StatelessWidget {
  const _Table(this.rows);
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    return _Card(
      padding: EdgeInsets.symmetric(
        horizontal: t.spacingLg,
        vertical: t.spacingXs,
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            Container(
              padding: EdgeInsets.symmetric(vertical: t.spacingSm),
              decoration: BoxDecoration(
                border: i == rows.length - 1
                    ? null
                    : Border(bottom: BorderSide(color: t.colorHairline)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 140,
                    child: Text(rows[i].$1, style: ty.label),
                  ),
                  Expanded(child: Text(rows[i].$2, style: ty.muted)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Tips extends StatelessWidget {
  const _Tips(this.designers, this.devs);
  final List<String> designers, devs;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    Widget column(IconData icon, String title, List<String> tips) => _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: t.iconMd, color: t.colorInk),
              SizedBox(width: t.spacingXs),
              Text(title, style: ty.label),
            ],
          ),
          SizedBox(height: t.spacingSm),
          for (final tip in tips)
            Padding(
              padding: EdgeInsets.only(bottom: t.spacingXs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(top: 7, end: 8),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: t.colorSignal,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(child: Text(tip, style: ty.muted)),
                ],
              ),
            ),
        ],
      ),
    );
    return _Grid(
      maxColumns: 2,
      minWidth: 260,
      children: [
        if (designers.isNotEmpty)
          column(Icons.brush_outlined, 'For designers', designers),
        if (devs.isNotEmpty) column(Icons.code, 'For developers', devs),
      ],
    );
  }
}

// ── 3 · How to build it ───────────────────────────────────────────────────────

/// Tokens as a table, with Figma-like chips and the Light and Dark values of the current brand.
class _TokenTable extends StatelessWidget {
  const _TokenTable(this.spec);
  final DocSpec spec;

  static Object? _value(BrewTokens t, String name) {
    final i = name.indexOf('/');
    if (i < 0) return null;
    final group = name.substring(0, i), key = name.substring(i + 1);
    return switch (group) {
      'color' => t.colors[key],
      'spacing' => t.spacing[key],
      'radius' => t.radius[key],
      'border' => t.border[key],
      'size' when key == 'tap-target' => t.sizeTapTarget,
      'icon' => switch (key) {
        'sm' => t.iconSm,
        'md' => t.iconMd,
        'lg' => t.iconLg,
        'stroke' => t.iconStroke,
        _ => null,
      },
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    final rooibos =
        t.colorObsidian == BrewTokens.rooibosLight.colorObsidian ||
        t.colorObsidian == BrewTokens.rooibosDark.colorObsidian;
    final light = rooibos ? BrewTokens.rooibosLight : BrewTokens.cremaLight;
    final dark = rooibos ? BrewTokens.rooibosDark : BrewTokens.cremaDark;
    Widget swatch(Color c) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: c,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: t.colorHairline),
        ),
      ),
    );
    Widget value(Object? v) => switch (v) {
      Color c => swatch(c),
      double d => Text(
        d == d.roundToDouble() ? d.toInt().toString() : '$d',
        style: ty.label,
      ),
      _ => Text('—', style: ty.muted),
    };
    Widget chip(String name) {
      final v = _value(light, name);
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: t.colorSurface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: t.colorHairline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (v is Color)
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: v,
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: t.colorHairline),
                ),
              )
            else
              Text(
                name.startsWith('Type') ? 'Aa' : '#',
                style: ty.caption.copyWith(fontWeight: FontWeight.w600),
              ),
            const SizedBox(width: 6),
            Text(name, style: ty.caption.copyWith(color: t.colorInk)),
          ],
        ),
      );
    }

    final names = [for (final e in spec.tokens.entries) ...e.value];
    TableRow row(List<Widget> cells, {bool last = false}) => TableRow(
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(bottom: BorderSide(color: t.colorHairline)),
      ),
      children: [
        for (final c in cells)
          Padding(
            padding: EdgeInsets.symmetric(vertical: t.spacingSm),
            child: c,
          ),
      ],
    );
    return _Card(
      padding: EdgeInsets.symmetric(
        horizontal: t.spacingLg,
        vertical: t.spacingXs,
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(3),
          1: FlexColumnWidth(1.3),
          2: FlexColumnWidth(1.3),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          row([
            Text('Token', style: ty.caption),
            Text('Light', style: ty.caption),
            Text('Dark', style: ty.caption),
          ]),
          for (var i = 0; i < names.length; i++)
            row([
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: chip(names[i]),
              ),
              value(_value(light, names[i])),
              _value(light, names[i]) is Color
                  ? value(_value(dark, names[i]))
                  : Text('same', style: ty.muted),
            ], last: i == names.length - 1),
        ],
      ),
    );
  }
}

/// Figma property → Flutter parameter, one halo row each.
class _MapList extends StatelessWidget {
  const _MapList(this.rows);
  final List<(String, String?, String)> rows;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    return Column(
      children: [
        for (final (prop, opts, code) in rows)
          Padding(
            padding: EdgeInsets.only(bottom: t.spacingXs),
            child: _Card(
              padding: EdgeInsets.symmetric(
                horizontal: t.spacingLg,
                vertical: t.spacingSm,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(prop, style: ty.label),
                        if (opts != null) Text(opts, style: ty.caption),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: t.spacingSm),
                    child: Text(
                      '→',
                      style: ty.row.copyWith(color: t.colorSignal),
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(code, style: ty.mono),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Title + text halo cards, two per row (edge cases, in code).
class _Cards extends StatelessWidget {
  const _Cards(this.items);
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    return _Grid(
      maxColumns: 2,
      minWidth: 260,
      children: [
        for (final (title, body) in items)
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: ty.label),
                if (body.isNotEmpty) ...[
                  SizedBox(height: t.spacing2xs),
                  Text(body, style: ty.muted),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _Code extends StatelessWidget {
  const _Code(this.code);
  final String code;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final full = "import 'package:brew_ui/brew_ui.dart';\n\n$code";
    // Code reads left to right in every language.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: EdgeInsets.all(t.spacingXl),
        decoration: BoxDecoration(
          color: t.colorObsidian,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            SizedBox(
              width: double.infinity,
              child: SelectableText(
                full,
                style: _Ty.of(context).mono.copyWith(color: t.colorOnObsidian),
              ),
            ),
            PositionedDirectional(
              top: 0,
              end: 0,
              child: BrewIconButton(
                icon: Icons.copy,
                label: 'Copy code',
                size: BrewIconButtonSize.small,
                onPressed: () => Clipboard.setData(ClipboardData(text: full)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Related components and where to find the source, as outlined pills.
class _Links extends StatelessWidget {
  const _Links({required this.spec, required this.related});
  final DocSpec spec;
  final List<String> related;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final ty = _Ty.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (related.isNotEmpty) ...[
          Text('Related', style: ty.caption),
          SizedBox(height: t.spacingXs),
          Wrap(
            spacing: t.spacingXs,
            runSpacing: t.spacingXs,
            children: [for (final r in related) _Pill(r)],
          ),
          SizedBox(height: t.spacingLg),
        ],
        Text('Source', style: ty.caption),
        SizedBox(height: t.spacingXs),
        Wrap(
          spacing: t.spacingXs,
          runSpacing: t.spacingXs,
          children: [
            if (spec.widget != null) _Pill('packages/brew_ui · ${spec.widget}'),
            if (spec.figmaUrl != null)
              _Pill(
                'Figma ↗',
                onTap: () => launchUrl(Uri.parse(spec.figmaUrl!)),
              ),
          ],
        ),
      ],
    );
  }
}
