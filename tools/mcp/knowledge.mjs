// Shared knowledge loader: everything the MCP server and the CLI can answer comes from these files.
// Sources: design-system/tokens/brew (DTCG + resolver) and design-system/catalog.json (from Figma).
import { readFileSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

export const root = join(dirname(fileURLToPath(import.meta.url)), '..', '..');
const read = p => readFileSync(join(root, p), 'utf8');
const BREW = 'design-system/tokens/brew';

// ---- tokens -------------------------------------------------------------------------------
const flat = (tree, prefix = '', out = {}) => {
  for (const [k, v] of Object.entries(tree)) {
    if (k.startsWith('$')) continue;
    if (v && typeof v === 'object' && '$value' in v) out[prefix + k] = v;
    else if (v && typeof v === 'object') flat(v, prefix + k + '.', out);
  }
  return out;
};
const resolver = () => JSON.parse(read(`${BREW}/brew.resolver.json`));
const fileTokens = ref => flat(JSON.parse(read(`${BREW}/${ref.replace('./', '')}`)));

/** Merge the files for one context (brand, theme, viewport, locale) in resolutionOrder. */
export function tokensFor(ctx = {}) {
  const r = resolver();
  const all = {};
  for (const { $ref } of r.resolutionOrder) {
    const [, kind, name] = $ref.split('/');
    const refs = kind === 'sets'
      ? r.sets[name].sources
      : r.modifiers[name].contexts[ctx[name] ?? r.modifiers[name].default];
    for (const s of refs) Object.assign(all, fileTokens(s.$ref));
  }
  const resolve = (v, depth = 0) => {
    if (depth > 20) throw new Error('reference loop');
    if (typeof v === 'string') {
      const m = v.match(/^\{([^}]+)\}$/);
      if (m) { const t = all[m[1]]; if (!t) throw new Error(`broken reference ${v}`); return resolve(t.$value, depth + 1); }
      return v;
    }
    if (Array.isArray(v)) return v.map(x => resolve(x, depth + 1));
    if (v && typeof v === 'object') return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, resolve(x, depth + 1)]));
    return v;
  };
  return Object.fromEntries(Object.entries(all).map(([k, t]) => [k, { type: t.$type, value: resolve(t.$value), description: t.$description }]));
}

const show = v => {
  if (v && v.colorSpace) return '#' + v.components.map(c => Math.round(c * 255).toString(16).padStart(2, '0')).join('') + (v.alpha != null && v.alpha < 1 ? ` @${v.alpha}` : '');
  if (v && v.unit) return `${v.value}${v.unit}`;
  return typeof v === 'object' ? JSON.stringify(v) : String(v);
};

/** The tokens components may use: everything in the Brand and Theme layers, with a value per brand × theme. */
export function loadTokens() {
  const r = resolver();
  const brands = Object.keys(r.modifiers.brand.contexts), themes = Object.keys(r.modifiers.theme.contexts);
  const semantic = new Set();
  for (const m of ['brand', 'theme']) for (const refs of Object.values(r.modifiers[m].contexts)) for (const s of refs) Object.keys(fileTokens(s.$ref)).forEach(k => semantic.add(k));
  const combos = brands.flatMap(b => themes.map(t => [`${b}/${t}`, tokensFor({ brand: b, theme: t })]));
  return [...semantic]
    .filter(n => !/^color\.(neutral|primary|accent|danger|warning|success|info)\./.test(n)) // brand colour roles feed the theme; components don't use them
    .sort()
    .map(n => ({ name: n.replaceAll('.', '/'), type: combos[0][1][n].type, description: combos.find(([, c]) => c[n].description)?.[1][n].description ?? null, value: Object.fromEntries(combos.map(([k, c]) => [k, show(c[n].value)])) }));
}
export function findTokens(query) {
  const q = query.toLowerCase().split(/\s+/).filter(Boolean);
  return loadTokens().filter(t => q.every(w => (t.name + ' ' + (t.description || '')).toLowerCase().includes(w)));
}

// ---- components ---------------------------------------------------------------------------
export const loadComponents = () => JSON.parse(read('design-system/catalog.json')).components;
export function findComponent(need) {
  const q = need.toLowerCase();
  const comps = loadComponents();
  const exact = comps.find(c => c.name.toLowerCase() === q);
  if (exact) return [exact];
  // Rare words count more (idf), so "on/off" finds Toggle and not every purpose that says "on".
  const docs = comps.map(c => new Set([c.name, c.purpose].join(' ').toLowerCase().split(/\W+/)));
  const asked = [...new Set(q.split(/\W+/).filter(w => w.length > 1))];
  const idf = w => Math.log((comps.length + 1) / (1 + docs.filter(d => d.has(w)).length));
  return comps
    .map((c, i) => ({ c, score: asked.reduce((s, w) => s + (docs[i].has(w) ? idf(w) : 0) + (c.name.toLowerCase().includes(w) ? 2 : 0), 0) }))
    .filter(x => x.score > 0).sort((a, b) => b.score - a.score).map(x => x.c);
}

// ---- rules --------------------------------------------------------------------------------
export const loadRules = () => read('design-system/system/composition-rules.md');
export const loadA11y = () => read('design-system/system/accessibility.md');
