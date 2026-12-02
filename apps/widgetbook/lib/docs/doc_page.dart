import 'package:brew_ui/brew_ui.dart';
import 'package:flutter/services.dart';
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

/// The Brew component page. Sections follow `docs/widgetbook-structure.md` §4.
///
/// What comes from Figma (catalog.json) and from the code (dartdoc) fills in by
/// itself: purpose, not for, platform and brand notes, text scaling, props,
/// tokens, the code snippet and the Figma link. The hand-written parts are optional:
/// a section only shows if it has content, so a new component starts with a
/// useful page and gets richer over time.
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
    // Same order as the Figma doc page: 1 what it is, 2 how to use it, 3 how to build it.
    return SizedBox.expand(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          vertical: t.spacing3xl,
          horizontal: t.spacingXl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Block(
                  title: null,
                  children: [
                    _Header(spec: s),
                    SizedBox(height: t.spacingXl),
                    _Stage(height: 280, child: hero),
                    if (s.useFor.isNotEmpty || s.useElse.isNotEmpty) ...[
                      SizedBox(height: t.spacingXl),
                      _UseCards(s.useFor, s.useElse),
                    ],
                  ],
                ),
                const _GroupHeading(
                  '1 · What it is',
                  'Variants and states, anatomy',
                ),
                if (variants.isNotEmpty || states.isNotEmpty)
                  _Block(
                    title: 'Variants & states',
                    children: [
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
                          _Examples(states, columns: 3),
                        ),
                    ],
                  ),
                if (anatomy != null ||
                    philosophy.isNotEmpty ||
                    s.textScaling != null)
                  _Block(
                    title: 'Anatomy & behaviour',
                    children: [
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
                      if (s.textScaling != null)
                        _Row('Text scaling', null, _Text(s.textScaling!)),
                    ],
                  ),
                const _GroupHeading(
                  '2 · How to use it',
                  'Do and don’t, accessibility, platforms',
                ),
                _Block(
                  title: 'Usage & accessibility',
                  children: [
                    if (pairs.isNotEmpty || s.notFor != null)
                      _Row(
                        'Do and don’t',
                        'Every rule with the picture that proves it.',
                        Column(
                          children: [
                            for (final p in pairs) _Pair(p),
                            if (s.notFor != null)
                              _Note(
                                icon: Icons.block,
                                title: 'Not for',
                                text: s.notFor!,
                              ),
                          ],
                        ),
                      ),
                    if (accessibility.isNotEmpty)
                      _Row(
                        'Accessibility',
                        'WCAG 2.2 AA. Each line is a test in code.',
                        _CardGrid([
                          for (final a in accessibility)
                            (
                              a.split(':').first,
                              a.contains(':')
                                  ? a.split(':').skip(1).join(':').trim()
                                  : '',
                            ),
                        ]),
                      ),
                    if (s.ios != null ||
                        s.android != null ||
                        s.web != null ||
                        s.brand != null)
                      _Row(
                        'Platforms and brands',
                        'Same component; each platform keeps its own feel.',
                        _Table([
                          if (s.ios != null) ('iOS', s.ios!),
                          if (s.android != null) ('Android', s.android!),
                          if (s.web != null) ('Web', s.web!),
                          if (s.brand != null) ('Crema and Rooibos', s.brand!),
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
                        null,
                        _Stage(height: 520, child: inContext!),
                      ),
                  ],
                ),
                const _GroupHeading(
                  '3 · How to build it',
                  'Tokens, Figma → Flutter, edge cases, code',
                ),
                _Block(
                  title: 'Handoff',
                  children: [
                    if (s.tokens.isNotEmpty)
                      _Row(
                        'Tokens',
                        'Every token it reads. Change one in Figma and every place follows.',
                        _TokenTable(s),
                      ),
                    if (s.figmaMap.isNotEmpty)
                      _Row(
                        'Figma → Flutter',
                        'Each Figma property becomes one parameter.',
                        _MapList(s.figmaMap),
                      ),
                    if (s.edgeCases.isNotEmpty)
                      _Row(
                        'Edge cases',
                        'What happens at the limits.',
                        _CardGrid(s.edgeCases),
                      ),
                    if (s.inCode.isNotEmpty)
                      _Row(
                        'In code',
                        'What Flutter gives you, and what to wire.',
                        _CardGrid(s.inCode),
                      ),
                    if (s.snippet != null)
                      _Row('Code', 'Copy, paste, rename.', _Code(s.snippet!)),
                    if (related.isNotEmpty)
                      _Row('Related', null, _Related(related)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "1 · What it is": the three groups of the Figma doc page.
class _GroupHeading extends StatelessWidget {
  const _GroupHeading(this.title, this.subtitle);
  final String title, subtitle;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(top: t.spacing3xl, bottom: t.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: text.headlineMedium),
          ),
          Text(
            subtitle,
            style: text.bodyLarge!.copyWith(color: t.colorInkMuted),
          ),
        ],
      ),
    );
  }
}

/// A block section: a halo squircle with a title, a hairline and rows (the Figma "section").
class _Block extends StatelessWidget {
  const _Block({required this.title, required this.children});
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    if (children.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: EdgeInsets.only(bottom: t.spacingXl),
      decoration: BoxDecoration(
        color: t.colorHalo,
        borderRadius: BorderRadius.circular(t.radius2xl),
      ),
      padding: EdgeInsets.all(t.spacing2xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Semantics(
              header: true,
              child: Text(
                title!,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            SizedBox(height: t.spacingLg),
            Divider(height: 1, thickness: t.borderSm, color: t.colorHairline),
          ],
          for (final c in children)
            Padding(
              padding: EdgeInsets.only(top: t.spacingXl),
              child: c,
            ),
        ],
      ),
    );
  }
}

/// Label on the start side, the stage on the end side; stacked on narrow screens.
class _Row extends StatelessWidget {
  const _Row(this.label, this.description, this.child);
  final String label;
  final String? description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.titleMedium),
        if (description != null) ...[
          SizedBox(height: t.spacing2xs),
          Text(
            description!,
            style: text.bodyMedium!.copyWith(color: t.colorInkMuted),
          ),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, c) => c.maxWidth >= 820
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 220, child: head),
                SizedBox(width: t.spacing2xl),
                Expanded(child: child),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                head,
                SizedBox(height: t.spacingSm),
                child,
              ],
            ),
    );
  }
}

class _Text extends StatelessWidget {
  const _Text(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodyMedium!
        .copyWith(color: context.brew.colorInkMuted),
  );
}

/// "Use it for" and "Use something else for", side by side.
class _UseCards extends StatelessWidget {
  const _UseCards(this.useFor, this.useElse);
  final List<String> useFor, useElse;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    Widget card(String title, Color dot, List<String> items) => Container(
      padding: EdgeInsets.all(t.spacingXl),
      decoration: BoxDecoration(
        color: t.colorSurface,
        borderRadius: BorderRadius.circular(t.radiusXl),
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
              Text(title, style: text.titleSmall),
            ],
          ),
          SizedBox(height: t.spacingSm),
          for (final i in items)
            Padding(
              padding: EdgeInsets.only(bottom: t.spacing2xs),
              child: Text(
                i,
                style: text.bodyMedium!.copyWith(color: t.colorInkMuted),
              ),
            ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, c) {
        final two = c.maxWidth >= 560;
        final w = two ? (c.maxWidth - t.spacingSm) / 2 : c.maxWidth;
        return Wrap(
          spacing: t.spacingSm,
          runSpacing: t.spacingSm,
          children: [
            SizedBox(
              width: w,
              child: card('Use it for', t.colorSuccessInk, useFor),
            ),
            SizedBox(
              width: w,
              child: card('Use something else for', t.colorDangerInk, useElse),
            ),
          ],
        );
      },
    );
  }
}

/// Title + text cards, two per row (edge cases, in code, accessibility).
class _CardGrid extends StatelessWidget {
  const _CardGrid(this.items);
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 520 ? 2 : 1;
        final w = (c.maxWidth - t.spacingSm * (cols - 1)) / cols;
        return Wrap(
          spacing: t.spacingSm,
          runSpacing: t.spacingSm,
          children: [
            for (final (title, body) in items)
              Container(
                width: w,
                padding: EdgeInsets.all(t.spacingLg),
                decoration: BoxDecoration(
                  color: t.colorSurface,
                  borderRadius: BorderRadius.circular(t.radiusXl),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleSmall),
                    if (body.isNotEmpty) ...[
                      SizedBox(height: t.spacing2xs),
                      Text(
                        body,
                        style: text.bodyMedium!.copyWith(
                          color: t.colorInkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A plain two-column table with hairlines (platforms).
class _Table extends StatelessWidget {
  const _Table(this.rows);
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: t.spacingLg,
        vertical: t.spacingXs,
      ),
      decoration: BoxDecoration(
        color: t.colorSurface,
        borderRadius: BorderRadius.circular(t.radiusXl),
      ),
      child: Column(
        children: [
          for (final (k, v) in rows)
            Container(
              padding: EdgeInsets.symmetric(vertical: t.spacingSm),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: t.colorHairline, width: t.borderSm),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 140, child: Text(k, style: text.titleSmall)),
                  Expanded(
                    child: Text(
                      v,
                      style: text.bodyMedium!.copyWith(color: t.colorInkMuted),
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

/// Figma property → Flutter parameter.
class _MapList extends StatelessWidget {
  const _MapList(this.rows);
  final List<(String, String?, String)> rows;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final (prop, opts, code) in rows)
          Container(
            margin: EdgeInsets.only(bottom: t.spacingXs),
            padding: EdgeInsets.symmetric(
              horizontal: t.spacingLg,
              vertical: t.spacingSm,
            ),
            decoration: BoxDecoration(
              color: t.colorSurface,
              borderRadius: BorderRadius.circular(t.radiusLg),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(prop, style: text.titleSmall),
                      if (opts != null)
                        Text(
                          opts,
                          style: text.bodySmall!.copyWith(
                            color: t.colorInkMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: t.spacingSm),
                  child: Icon(
                    Icons.arrow_forward,
                    size: t.iconSm,
                    color: t.colorSignal,
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      code,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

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
    final text = Theme.of(context).textTheme;
    final rooibos =
        t.colorObsidian == BrewTokens.rooibosLight.colorObsidian ||
        t.colorObsidian == BrewTokens.rooibosDark.colorObsidian;
    final light = rooibos ? BrewTokens.rooibosLight : BrewTokens.cremaLight;
    final dark = rooibos ? BrewTokens.rooibosDark : BrewTokens.cremaDark;
    Widget cell(Object? v) => switch (v) {
      Color c => Align(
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
      ),
      double d => Text(
        d == d.roundToDouble() ? d.toInt().toString() : '$d',
        style: text.titleSmall,
      ),
      _ => Text('—', style: text.bodyMedium!.copyWith(color: t.colorInkMuted)),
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
                style: text.labelSmall!.copyWith(color: t.colorInkMuted),
              ),
            const SizedBox(width: 6),
            Text(name, style: text.labelMedium),
          ],
        ),
      );
    }

    final names = [for (final e in spec.tokens.entries) ...e.value];
    TableRow row(List<Widget> cells, {bool header = false}) => TableRow(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: t.colorHairline, width: t.borderSm),
        ),
      ),
      children: [
        for (final c in cells)
          Padding(
            padding: EdgeInsets.symmetric(vertical: t.spacingSm),
            child: c,
          ),
      ],
    );
    final head = text.labelMedium!.copyWith(color: t.colorInkMuted);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: t.spacingLg,
        vertical: t.spacingXs,
      ),
      decoration: BoxDecoration(
        color: t.colorSurface,
        borderRadius: BorderRadius.circular(t.radiusXl),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(3),
          1: FlexColumnWidth(1.4),
          2: FlexColumnWidth(1.4),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          row([
            Text('Token', style: head),
            Text('Light', style: head),
            Text('Dark', style: head),
          ], header: true),
          for (final n in names)
            row([
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: chip(n),
              ),
              cell(_value(light, n)),
              _value(light, n) is Color
                  ? cell(_value(dark, n))
                  : Text(
                      'same',
                      style: text.bodyMedium!.copyWith(color: t.colorInkMuted),
                    ),
            ]),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.spec});
  final DocSpec spec;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    final purpose = spec.purpose?.split(RegExp(r'(?<=\.)\s')).first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: t.spacingXs,
          runSpacing: t.spacingXs,
          children: [
            if (spec.level != null)
              BrewChip(
                label: spec.level![0].toUpperCase() + spec.level!.substring(1),
              ),
            BrewChip(
              label: spec.status == 'built' ? 'Built in Flutter' : 'Designed',
              tone: spec.status == 'built'
                  ? BrewChipTone.success
                  : BrewChipTone.warning,
              dot: true,
            ),
            if (spec.widget != null)
              BrewChip(label: spec.widget!, tone: BrewChipTone.info),
          ],
        ),
        SizedBox(height: t.spacingSm),
        Text(spec.name, style: text.displayLarge),
        if (purpose != null) ...[
          SizedBox(height: t.spacingXs),
          Text(
            purpose,
            style: text.bodyLarge!.copyWith(color: t.colorInkMuted),
          ),
        ],
        if (spec.figmaUrl != null) ...[
          SizedBox(height: t.spacingLg),
          BrewTextButton(
            label: 'Open in Figma',
            icon: Icons.open_in_new,
            onPressed: () => launchUrl(Uri.parse(spec.figmaUrl!)),
          ),
        ],
      ],
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage({required this.child, this.height});
  final Widget child;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return Container(
      constraints: BoxConstraints(minHeight: height ?? 160),
      decoration: BoxDecoration(
        color: t.colorSurface,
        borderRadius: BorderRadius.circular(t.radiusXl),
      ),
      padding: EdgeInsets.all(t.spacingXl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: height == null ? 112 : height! - 48,
            child: Center(child: child),
          ),
        ],
      ),
    );
  }
}

class _Philosophy extends StatelessWidget {
  const _Philosophy(this.beliefs);
  final List<String> beliefs;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.all(t.spacing2xl),
      decoration: BoxDecoration(
        color: t.colorObsidian,
        borderRadius: BorderRadius.circular(t.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            beliefs.first,
            style: text.titleLarge!.copyWith(color: t.colorOnObsidian),
          ),
          SizedBox(height: t.spacingSm),
          for (final b in beliefs.skip(1))
            Padding(
              padding: EdgeInsets.only(top: t.spacing2xs),
              child: Text(
                b,
                style: text.bodyMedium!.copyWith(
                  color: t.colorOnObsidian.withValues(alpha: .8),
                ),
              ),
            ),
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
    final text = Theme.of(context).textTheme;
    Widget marker(int n) => Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: t.colorSignal, shape: BoxShape.circle),
      child: Text(
        '$n',
        style: text.bodySmall!.copyWith(
          color: t.colorOnObsidian,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    return Container(
      padding: EdgeInsets.all(t.spacingXl),
      decoration: BoxDecoration(
        color: t.colorSurface,
        borderRadius: BorderRadius.circular(t.radiusXl),
      ),
      child: Wrap(
        spacing: t.spacing3xl,
        runSpacing: t.spacingXl,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(width: 320, height: 200, child: Center(child: example)),
          SizedBox(
            width: 420,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < parts.length; i++)
                  Padding(
                    padding: EdgeInsets.only(bottom: t.spacingSm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        marker(i + 1),
                        SizedBox(width: t.spacingSm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(parts[i].$1, style: text.labelLarge),
                              Text(
                                parts[i].$2,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Examples extends StatelessWidget {
  const _Examples(this.examples, {this.columns = 2});
  final List<DocExample> examples;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth < 560 ? 1 : columns;
        final w = (c.maxWidth - t.spacingSm * (cols - 1)) / cols;
        return Wrap(
          spacing: t.spacingSm,
          runSpacing: t.spacingSm,
          children: [
            for (final e in examples)
              SizedBox(
                width: w,
                child: Container(
                  decoration: BoxDecoration(
                    color: t.colorSurface,
                    borderRadius: BorderRadius.circular(t.radiusXl),
                  ),
                  padding: EdgeInsets.all(t.spacingXl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 120, child: Center(child: e.child)),
                      SizedBox(height: t.spacingSm),
                      Text(
                        e.name,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      if (e.caption != null)
                        Text(
                          e.caption!,
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(color: t.colorInkMuted),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair(this.pair);
  final DocPair pair;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    Widget side(bool good, String label, Widget example) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 140,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.colorSurface,
              borderRadius: BorderRadius.circular(t.radiusXl),
            ),
            child: example,
          ),
          SizedBox(height: t.spacingXs),
          Row(
            children: [
              Icon(
                good ? Icons.check_circle_outline : Icons.cancel_outlined,
                size: t.iconSm,
                color: good ? t.colorSuccessInk : t.colorDangerInk,
              ),
              SizedBox(width: t.spacing2xs),
              Text(
                good ? 'Do' : "Don't",
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(color: t.colorInkMuted),
          ),
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: t.spacingXl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          side(true, pair.doText, pair.doExample),
          SizedBox(width: t.spacingSm),
          side(false, pair.dontText, pair.dontExample),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.title, required this.text});
  final IconData icon;
  final String title, text;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final s = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: t.spacingSm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: t.iconMd, color: t.colorInkMuted),
          SizedBox(width: t.spacingSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: s.labelLarge),
                Text(
                  text,
                  style: s.bodyMedium!.copyWith(color: t.colorInkMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Code extends StatelessWidget {
  const _Code(this.code);
  final String code;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    // Code reads left to right in every language.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: EdgeInsets.all(t.spacingXl),
        decoration: BoxDecoration(
          color: t.colorObsidian,
          borderRadius: BorderRadius.circular(t.radiusXl),
        ),
        child: Stack(
          children: [
            SelectableText(
              code,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                height: 1.5,
                color: t.colorOnObsidian,
              ),
            ),
            PositionedDirectional(
              top: 0,
              end: 0,
              child: BrewIconButton(
                icon: Icons.copy,
                label: 'Copy code',
                size: BrewIconButtonSize.small,
                onPressed: () => Clipboard.setData(ClipboardData(text: code)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Related extends StatelessWidget {
  const _Related(this.names);
  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return Wrap(
      spacing: t.spacingSm,
      runSpacing: t.spacingSm,
      children: [
        for (final n in names)
          SizedBox(
            width: 260,
            child: BrewListGroup(
              children: [
                BrewListItem(
                  title: n,
                  supporting: brewCatalog[n]?.purpose
                      ?.split(RegExp(r'(?<=\.)\s'))
                      .first,
                  showChevron: false,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Tips extends StatelessWidget {
  const _Tips(this.designers, this.devs);
  final List<String> designers, devs;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final text = Theme.of(context).textTheme;
    Widget column(IconData icon, String title, List<String> tips) => Container(
      padding: EdgeInsets.all(t.spacingXl),
      decoration: BoxDecoration(
        color: t.colorSurface,
        borderRadius: BorderRadius.circular(t.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: t.iconMd, color: t.colorInk),
              SizedBox(width: t.spacingXs),
              Text(title, style: text.labelLarge),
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
                    padding: EdgeInsets.only(top: 7, right: t.spacingXs),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: t.colorSignal,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      tip,
                      style: text.bodyMedium!.copyWith(color: t.colorInkMuted),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    final cols = [
      if (designers.isNotEmpty)
        column(Icons.brush_outlined, 'For designers', designers),
      if (devs.isNotEmpty) column(Icons.code, 'For developers', devs),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final two = c.maxWidth >= 560 && cols.length == 2;
        final w = two ? (c.maxWidth - t.spacingSm) / 2 : c.maxWidth;
        return Wrap(
          spacing: t.spacingSm,
          runSpacing: t.spacingSm,
          children: [for (final col in cols) SizedBox(width: w, child: col)],
        );
      },
    );
  }
}
