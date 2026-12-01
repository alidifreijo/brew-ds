#!/usr/bin/env node
// Brew tokens → Dart. Reads design-system/tokens/brew/brew.resolver.json and writes
// packages/brew_ui/lib/src/tokens/brew_tokens.g.dart. Run: npm run tokens:flutter
//
// One Dart class per axis of the resolver:
//   BrewTokens      brand × theme  (4 instances)  colours, spacing, radius, motion… → a ThemeExtension
//   BrewViewport    viewport       (3 instances)  grid, layout, breakpoints
//   BrewLocale      locale         (3 instances)  font, direction, tracking
//   BrewTypography  viewport × locale (9)          the six text styles, fully resolved
// Every value comes from tokensFor() in tools/mcp/knowledge.mjs, the same resolver agents use.
import { writeFileSync, mkdirSync, readFileSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { tokensFor, root } from '../mcp/knowledge.mjs';

const BREW = join(root, 'design-system/tokens/brew');
const OUT = join(root, 'packages/brew_ui/lib/src/tokens/brew_tokens.g.dart');
const resolver = JSON.parse(readFileSync(join(BREW, 'brew.resolver.json'), 'utf8'));
const contexts = m => Object.keys(resolver.modifiers[m].contexts);
const [brands, themes, viewports, locales] = ['brand', 'theme', 'viewport', 'locale'].map(contexts);
const BUNDLED_FONTS = new Set(['Inter']); // fonts shipped inside brew_ui (pubspec.yaml › flutter › fonts)

// ---- names ---------------------------------------------------------------------------------
const camel = s => s.split(/[.\-\/]/).map((p, i) => (i ? p[0].toUpperCase() + p.slice(1) : p)).join('')
  .replace(/^(\d)/, 'x$1');
const pascal = s => { const c = camel(s); return c[0].toUpperCase() + c.slice(1); };
// spacing.2xl → spacing2xl ; size.tap-target → sizeTapTarget
const field = name => camel(name).replace(/\.(\w)/g, (_, c) => c.toUpperCase());

// ---- values → Dart -------------------------------------------------------------------------
const n = v => { const s = String(Math.round(v * 10000) / 10000); return s.includes('.') ? s : s + '.0'; };
const px = v => n(v.value);
const color = c => `Color.from(alpha: ${n(c.alpha ?? 1)}, red: ${n(c.components[0])}, green: ${n(c.components[1])}, blue: ${n(c.components[2])})`;
const weight = w => `FontWeight.w${Math.round(w / 100) * 100}`;
const family = f => Array.isArray(f) ? f : [f];
const textStyle = t => {
  const [first, ...fallback] = family(t.fontFamily);
  const pkg = BUNDLED_FONTS.has(first) ? `, package: 'brew_ui'` : '';
  const fb = fallback.length ? `, fontFamilyFallback: [${fallback.map(f => `'${f}'`).join(', ')}]` : '';
  return `TextStyle(fontFamily: '${first}'${pkg}${fb}, fontSize: ${px(t.fontSize)}, fontWeight: ${weight(t.fontWeight)}, letterSpacing: ${px(t.letterSpacing)}, height: ${n(t.lineHeight)})`;
};
const shadow = s => `[BoxShadow(color: ${color(s.color)}, offset: Offset(${px(s.offsetX)}, ${px(s.offsetY)}), blurRadius: ${px(s.blur)}, spreadRadius: ${px(s.spread)})]`;

// One entry per field: Dart type, how to write a value, how to lerp it.
const KIND = {
  color: { type: 'Color', val: color, lerp: f => `Color.lerp(${f}, other.${f}, t)!` },
  dimension: { type: 'double', val: px, lerp: f => `lerpDouble(${f}, other.${f}, t)!` },
  number: { type: 'double', val: n, lerp: f => `lerpDouble(${f}, other.${f}, t)!` },
  duration: { type: 'Duration', val: d => `Duration(milliseconds: ${Math.round(d.value)})`, lerp: f => `t < 0.5 ? ${f} : other.${f}` },
  cubicBezier: { type: 'Cubic', val: b => `Cubic(${b.map(n).join(', ')})`, lerp: f => `t < 0.5 ? ${f} : other.${f}` },
  shadow: { type: 'List<BoxShadow>', val: shadow, lerp: f => `BoxShadow.lerpList(${f}, other.${f}, t)!` },
};

// ---- which tokens go where -----------------------------------------------------------------
const keysOf = file => {
  const out = [];
  const walk = (t, p = '') => {
    for (const [k, v] of Object.entries(t)) {
      if (k.startsWith('$')) continue;
      if (v && typeof v === 'object' && '$value' in v) out.push(p + k);
      else if (v && typeof v === 'object') walk(v, p + k + '.');
    }
  };
  walk(JSON.parse(readFileSync(join(BREW, file), 'utf8')));
  return out;
};
const ref = (m, ctx) => resolver.modifiers[m].contexts[ctx][0].$ref.replace('./', '');
// Components read: every Theme token, plus the Brand tokens that are not colour roles.
const themeKeys = keysOf(ref('theme', themes[0]));
const brandKeys = keysOf(ref('brand', brands[0])).filter(k => !k.startsWith('color.'));
const sharedKeys = [...themeKeys, ...brandKeys];

const describe = (ctx, keys) => {
  const all = tokensFor(ctx);
  return keys.map(k => ({ key: k, field: field(k), type: all[k].type, value: all[k].value, description: all[k].description }));
};
const doc = (d, indent = '  ') => (d ? `${indent}/// ${d.replace(/\n/g, ' ')}\n` : '');

// ---- BrewTokens (ThemeExtension) -----------------------------------------------------------
const combos = brands.flatMap(b => themes.map(t => ({ b, t, name: camel(`${b}-${t}`), tokens: describe({ brand: b, theme: t }, sharedKeys) })));
const fields = combos[0].tokens;
for (const f of fields) if (!KIND[f.type]) throw new Error(`No Dart mapping for $type "${f.type}" (${f.key})`);

let dart = `// GENERATED FILE. Do not edit by hand.
// Source: design-system/tokens/brew (exported from Figma). Generator: tools/tokens/build_flutter.mjs
// Run \`npm run tokens:flutter\` after every token export.
// ignore_for_file: lines_longer_than_80_chars

import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// The brands in Brew: ${brands.join(', ')}.
enum BrewBrand { ${brands.map(camel).join(', ')} }

/// The themes in Brew: ${themes.join(', ')}.
enum BrewThemeMode { ${themes.map(camel).join(', ')} }

/// Brand × theme tokens. Components read only these.
///
/// Get them with \`BrewTokens.of(context)\`. The ${combos.length} instances below are the same class,
/// so a token that exists in one brand or theme exists in all of them, or this file doesn't compile.
@immutable
class BrewTokens extends ThemeExtension<BrewTokens> {
  const BrewTokens({
${fields.map(f => `    required this.${f.field},`).join('\n')}
  });

${fields.map(f => `${doc(f.description)}  final ${KIND[f.type].type} ${f.field};`).join('\n\n')}

${combos.map(c => `  /// ${pascal(c.b)} · ${pascal(c.t)}
  static const ${c.name} = BrewTokens(
${c.tokens.map(f => `    ${f.field}: ${KIND[f.type].val(f.value)},`).join('\n')}
  );`).join('\n\n')}

  /// Every token of a group by its Figma name, for galleries and docs (e.g. colors['ink-muted']).
${['color', 'spacing', 'radius', 'border'].map(g => {
  const fs = fields.filter(f => f.key.startsWith(g + '.') && KIND[f.type].type !== 'List<BoxShadow>');
  return `  Map<String, ${KIND[fs[0].type].type}> get ${g === 'color' ? 'colors' : g} => {${fs.map(f => `'${f.key.slice(g.length + 1)}': ${f.field}`).join(', ')}};`;
}).join('\n')}

  /// The tokens for one brand and theme.
  static BrewTokens resolve(BrewBrand brand, BrewThemeMode theme) => switch ((brand, theme)) {
${combos.map(c => `        (BrewBrand.${camel(c.b)}, BrewThemeMode.${camel(c.t)}) => ${c.name},`).join('\n')}
      };

  /// The tokens of the nearest Brew theme. Throws if the app is not wrapped in a Brew theme.
  static BrewTokens of(BuildContext context) {
    final t = Theme.of(context).extension<BrewTokens>();
    assert(t != null, 'No BrewTokens found. Use brewTheme(...) in MaterialApp.theme.');
    return t!;
  }

  @override
  BrewTokens copyWith({
${fields.map(f => `    ${KIND[f.type].type}? ${f.field},`).join('\n')}
  }) =>
      BrewTokens(
${fields.map(f => `        ${f.field}: ${f.field} ?? this.${f.field},`).join('\n')}
      );

  @override
  BrewTokens lerp(covariant ThemeExtension<BrewTokens>? other, double t) {
    if (other is! BrewTokens) return this;
    return BrewTokens(
${fields.map(f => `      ${f.field}: ${KIND[f.type].lerp(f.field)},`).join('\n')}
    );
  }
}
`;

// ---- BrewViewport --------------------------------------------------------------------------
const vpKeys = keysOf(ref('viewport', viewports[0])).filter(k => !k.startsWith('typography.'));
const isCount = f => f.type === 'number' && /columns/i.test(f.key);
const vps = viewports.map(v => ({ v, tokens: describe({ viewport: v }, vpKeys) }));
const vpFields = vps[0].tokens;
dart += `
/// Layout tokens for one viewport. Pick with \`BrewViewport.forWidth(MediaQuery.sizeOf(context).width)\`.
@immutable
class BrewViewport {
  const BrewViewport({required this.name, ${vpFields.map(f => `required this.${f.field}`).join(', ')}});

  /// ${viewports.join(' | ')}
  final String name;

${vpFields.map(f => `${doc(f.description)}  final ${isCount(f) ? 'int' : 'double'} ${f.field};`).join('\n')}

${vps.map(x => `  static const ${camel(x.v)} = BrewViewport(name: '${x.v}', ${x.tokens.map(f => `${f.field}: ${isCount(f) ? Math.round(f.value) : KIND[f.type].val(f.value)}`).join(', ')});`).join('\n')}

  static const all = [${viewports.map(camel).join(', ')}];

  /// The widest viewport whose minimum width fits.
  static BrewViewport forWidth(double width) =>
      all.lastWhere((v) => width >= v.breakpointMinWidth, orElse: () => all.first);
}
`;

// ---- BrewLocale ----------------------------------------------------------------------------
const lcs = locales.map(l => {
  const t = tokensFor({ locale: l });
  return { l, font: family(t['font.sans'].value), dir: t['text.direction'].value, td: t['tracking.display'].value, tt: t['tracking.title'].value };
});
dart += `
/// Script and direction for one locale.
@immutable
class BrewLocale {
  const BrewLocale({required this.name, required this.fontFamily, required this.textDirection, required this.trackingDisplay, required this.trackingTitle});

  /// ${locales.join(' | ')}
  final String name;
  final String fontFamily;
  final TextDirection textDirection;
  final double trackingDisplay;
  final double trackingTitle;

${lcs.map(x => `  static const ${camel(x.l)} = BrewLocale(name: '${x.l}', fontFamily: '${x.font[0]}', textDirection: TextDirection.${x.dir}, trackingDisplay: ${px(x.td)}, trackingTitle: ${px(x.tt)});`).join('\n')}

  static const all = [${locales.map(camel).join(', ')}];
}
`;

// ---- BrewTypography ------------------------------------------------------------------------
const styleKeys = [...keysOf(ref('viewport', viewports[0])), ...keysOf(resolver.sets.typography?.sources?.[0]?.$ref?.replace('./', '') ?? 'tokens/typography.tokens.json')]
  .filter(k => k.startsWith('typography.'));
const styleNames = [...new Set(styleKeys)];
const tys = viewports.flatMap(v => locales.map(l => ({ v, l, name: camel(`${v}-${l}`), t: tokensFor({ viewport: v, locale: l }) })));
dart += `
/// The six Brew text styles, resolved for one viewport and locale.
@immutable
class BrewTypography {
  const BrewTypography({${styleNames.map(s => `required this.${field(s.replace('typography.', ''))}`).join(', ')}});

${styleNames.map(s => `  final TextStyle ${field(s.replace('typography.', ''))};`).join('\n')}

${tys.map(x => `  static const ${x.name} = BrewTypography(${styleNames.map(s => `${field(s.replace('typography.', ''))}: ${textStyle(x.t[s].value)}`).join(', ')});`).join('\n')}

  static BrewTypography resolve(BrewViewport viewport, BrewLocale locale) => switch ((viewport.name, locale.name)) {
${tys.map(x => `        ('${x.v}', '${x.l}') => ${x.name},`).join('\n')}
        _ => ${tys[0].name},
      };
}
`;

mkdirSync(dirname(OUT), { recursive: true });
writeFileSync(OUT, dart);
console.log(`brew_tokens.g.dart: ${fields.length} tokens × ${combos.length} brand/theme, ${viewports.length} viewports, ${locales.length} locales, ${styleNames.length} text styles × ${tys.length}`);
