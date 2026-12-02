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
                _Header(spec: s),
                SizedBox(height: t.spacingXl),
                _Stage(height: 280, child: hero),
                if (philosophy.isNotEmpty)
                  _Section(
                    'Philosophy',
                    Icons.lightbulb_outline,
                    _Philosophy(philosophy),
                  ),
                if (anatomy != null)
                  _Section(
                    'Anatomy',
                    Icons.category_outlined,
                    _Anatomy(anatomy!, anatomyParts),
                  ),
                if (variants.isNotEmpty)
                  _Section(
                    'Variants',
                    Icons.layers_outlined,
                    _Examples(variants),
                  ),
                if (states.isNotEmpty)
                  _Section(
                    'States',
                    Icons.toggle_on_outlined,
                    _Examples(states, columns: 3),
                  ),
                if (pairs.isNotEmpty || s.notFor != null)
                  _Section(
                    'Usage',
                    Icons.rule,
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
                if (accessibility.isNotEmpty || s.textScaling != null)
                  _Section(
                    'Accessibility',
                    Icons.accessibility_new,
                    _Bullets([
                      ...accessibility,
                      if (s.textScaling != null) 'Text size: ${s.textScaling}',
                    ]),
                  ),
                if (s.ios != null ||
                    s.android != null ||
                    s.web != null ||
                    s.brand != null)
                  _Section(
                    'Platforms and brands',
                    Icons.devices_outlined,
                    Column(
                      children: [
                        if (s.ios != null)
                          _Note(
                            icon: Icons.phone_iphone,
                            title: 'iOS',
                            text: s.ios!,
                          ),
                        if (s.android != null)
                          _Note(
                            icon: Icons.android,
                            title: 'Android',
                            text: s.android!,
                          ),
                        if (s.web != null)
                          _Note(
                            icon: Icons.language,
                            title: 'Web',
                            text: s.web!,
                          ),
                        if (s.brand != null)
                          _Note(
                            icon: Icons.palette_outlined,
                            title: 'Crema and Rooibos',
                            text: s.brand!,
                          ),
                      ],
                    ),
                  ),
                if (designerTips.isNotEmpty || devTips.isNotEmpty)
                  _Section(
                    'Tips',
                    Icons.tips_and_updates_outlined,
                    _Tips(designerTips, devTips),
                  ),
                if (s.snippet != null)
                  _Section('Code', Icons.code, _Code(s.snippet!)),
                if (s.props.isNotEmpty || s.tokens.isNotEmpty)
                  _Section('Props and tokens', Icons.tune, _PropsAndTokens(s)),
                if (inContext != null)
                  _Section(
                    'In context',
                    Icons.smartphone,
                    _Stage(height: 520, child: inContext!),
                  ),
                if (related.isNotEmpty)
                  _Section('Related', Icons.link, _Related(related)),
              ],
            ),
          ),
        ),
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
            trailingIcon: Icons.open_in_new,
            onPressed: () => launchUrl(Uri.parse(spec.figmaUrl!)),
          ),
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.icon, this.child);
  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    return Padding(
      padding: EdgeInsets.only(top: t.spacing3xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: t.iconSm, color: t.colorInkMuted),
              SizedBox(width: t.spacingXs),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge!
                      .copyWith(color: t.colorInkMuted),
                ),
              ),
            ],
          ),
          SizedBox(height: t.spacingSm),
          child,
        ],
      ),
    );
  }
}

/// A surface squircle that centres a live example.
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

class _Bullets extends StatelessWidget {
  const _Bullets(this.items);
  final List<String> items;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final i in items)
        _Note(
          icon: Icons.check,
          title: i.split(':').first,
          text: i.contains(':') ? i.split(':').skip(1).join(':').trim() : '',
        ),
    ],
  );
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

class _PropsAndTokens extends StatelessWidget {
  const _PropsAndTokens(this.spec);
  final DocSpec spec;

  @override
  Widget build(BuildContext context) {
    final t = context.brew;
    final s = Theme.of(context).textTheme;
    final muted = s.bodyMedium!.copyWith(color: t.colorInkMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (spec.props.isNotEmpty)
          BrewListGroup(
            header: 'Figma properties',
            children: [
              for (final p in spec.props)
                BrewListItem(
                  title: p.name,
                  supporting: [
                    p.type,
                    if (p.options != null) p.options,
                    if (p.defaultValue != null) 'default: ${p.defaultValue}',
                  ].whereType<String>().join(' · '),
                ),
            ],
          ),
        SizedBox(height: t.spacingXl),
        if (spec.tokens.isNotEmpty)
          Wrap(
            spacing: t.spacingXs,
            runSpacing: t.spacingXs,
            children: [
              for (final e in spec.tokens.entries)
                for (final tok in e.value) BrewChip(label: tok),
            ],
          ),
        SizedBox(height: t.spacingXs),
        Text(
          'Tokens this component reads. Change one in Figma and every place that uses it follows.',
          style: muted,
        ),
      ],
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
