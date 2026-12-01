// Brew DTCG exporter — core. Reads local variables + styles and returns { path: jsonString }.
// Shared by the plugin (code.js) and by tests. Plain Plugin API, no dependencies.

async function buildDTCG(systemName) {
  const collections = await figma.variables.getLocalVariableCollectionsAsync();
  const byId = {};          // variableId -> { v, col }
  for (const col of collections) {
    for (const id of col.variableIds) {
      const v = await figma.variables.getVariableByIdAsync(id);
      if (v) byId[id] = { v, col };
    }
  }

  // ---------- helpers ----------
  const slug = s => {
    const a = s.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase()
      .replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
    return a || 'mode';
  };
  const ref = name => '{' + name.split('/').join('.') + '}';
  const hex2 = x => Math.round(x * 255).toString(16).padStart(2, '0');
  const r4 = x => Math.round(x * 10000) / 10000;
  const colorValue = c => ({
    colorSpace: 'srgb', components: [r4(c.r), r4(c.g), r4(c.b)],
    alpha: r4(c.a === undefined ? 1 : c.a),
    hex: ('#' + hex2(c.r) + hex2(c.g) + hex2(c.b)).toUpperCase()
  });
  const put = (tree, path, token) => {
    const parts = path.split('/'); let d = tree;
    for (const p of parts.slice(0, -1)) d = d[p] = d[p] || {};
    d[parts[parts.length - 1]] = token;
  };

  // Decide the DTCG type of a variable from its Figma type, scopes and name.
  function dtcgType(v) {
    const n = v.name, s = v.scopes || [];
    if (v.resolvedType === 'COLOR') return 'color';
    if (v.resolvedType === 'BOOLEAN') return null;
    if (v.resolvedType === 'STRING') {
      if (s.includes('FONT_FAMILY') || /font\/(family|sans)/.test(n)) return 'fontFamily';
      if (/easing|cubic/.test(n)) return 'cubicBezier';
      return null; // no DTCG type (e.g. text direction)
    }
    if (/duration/.test(n)) return 'duration';
    if (/opacity/.test(n) || s.includes('OPACITY')) return 'number';
    if (/columns|count/.test(n) || /A count/.test(v.description || '')) return 'number';
    return 'dimension';
  }
  function rawToDTCG(type, raw) {
    switch (type) {
      case 'color': return colorValue(raw);
      case 'dimension': return { value: raw, unit: 'px' };
      case 'duration': return { value: raw, unit: 'ms' };
      case 'number': return /opacity/.test(curName) ? r4(raw / 100) : raw;
      case 'fontFamily': return [raw, 'sans-serif'];
      case 'cubicBezier': {
        const m = String(raw).match(/-?[\d.]+/g) || [];
        return m.slice(0, 4).map(Number);
      }
      default: return raw;
    }
  }
  let curName = '';

  // Resolve a variable to a raw value for a chosen mode per collection (for ratios).
  function resolveRaw(id, modeFor) {
    let e = byId[id], guard = 0;
    while (e && guard++ < 10) {
      const mode = modeFor[e.col.id] || e.col.defaultModeId;
      const val = e.v.valuesByMode[mode];
      if (val && val.type === 'VARIABLE_ALIAS') e = byId[val.id];
      else return val;
    }
    return undefined;
  }

  // ---------- variables: one file per collection × mode ----------
  const files = {};          // path -> tree
  const resolver = { name: systemName, version: '2025-10-01', sets: {}, modifiers: {}, resolutionOrder: [] };
  const fileFor = {};        // collectionId -> { modeId: path }
  for (const col of collections) {
    const single = col.modes.length === 1;
    fileFor[col.id] = {};
    for (const m of col.modes) {
      const path = single ? `tokens/${slug(col.name)}.tokens.json` : `tokens/${slug(col.name)}/${slug(m.name)}.tokens.json`;
      fileFor[col.id][m.modeId] = path;
      const tree = files[path] = {};
      for (const id of col.variableIds) {
        const e = byId[id]; if (!e) continue; const v = e.v;
        const type = dtcgType(v); curName = v.name;
        const val = v.valuesByMode[m.modeId];
        const token = {};
        if (type) token.$type = type;
        if (val && val.type === 'VARIABLE_ALIAS') {
          const target = byId[val.id]; if (!target) continue;
          token.$value = ref(target.v.name);
        } else {
          token.$value = rawToDTCG(type, val);
        }
        if (v.description) token.$description = v.description;
        if (!type) token.$extensions = { 'figma.resolvedType': v.resolvedType };
        if (v.scopes && v.scopes.length === 0) token.$extensions = Object.assign(token.$extensions || {}, { 'figma.hidden': true });
        put(tree, v.name, token);
      }
    }
    const key = slug(col.name);
    if (single) {
      resolver.sets[key] = { sources: [{ $ref: './' + fileFor[col.id][col.modes[0].modeId] }] };
      resolver.resolutionOrder.push({ $ref: '#/sets/' + key });
    } else {
      const contexts = {};
      for (const m of col.modes) contexts[slug(m.name)] = [{ $ref: './' + fileFor[col.id][m.modeId] }];
      const def = col.modes.find(m => m.modeId === col.defaultModeId);
      resolver.modifiers[key] = { default: slug(def.name), contexts };
      resolver.resolutionOrder.push({ $ref: '#/modifiers/' + key });
    }
  }

  // ---------- text styles -> typography tokens ----------
  const weight = style => ({ Thin: 100, Light: 300, Regular: 400, Medium: 500, 'Semi Bold': 600, Bold: 700, 'Extra Bold': 800, Black: 900 }[style] || 400);
  const typoBase = {};
  for (const st of await figma.getLocalTextStylesAsync()) {
    const bv = st.boundVariables || {};
    const name = 'typography/' + st.name.split('/').pop();
    const varRef = (k, fallback) => bv[k] && byId[bv[k].id] ? ref(byId[bv[k].id].v.name) : fallback;
    const ls = st.letterSpacing.unit === 'PERCENT' ? r4(st.letterSpacing.value / 100 * st.fontSize) : st.letterSpacing.value;
    const make = (lineHeight) => ({ $type: 'typography', $value: {
      fontFamily: varRef('fontFamily', [st.fontName.family, 'sans-serif']),
      fontSize: varRef('fontSize', { value: st.fontSize, unit: 'px' }),
      fontWeight: weight(st.fontName.style),
      letterSpacing: varRef('letterSpacing', { value: ls, unit: 'px' }),
      lineHeight
    }, $description: 'From text style ' + st.name + '. lineHeight is a ratio.' });
    // If size or line height comes from a multi-mode collection, the ratio differs per mode:
    const multi = ['fontSize', 'lineHeight'].map(k => bv[k] && byId[bv[k].id]).find(e => e && e.col.modes.length > 1);
    if (multi) {
      for (const m of multi.col.modes) {
        const modeFor = { [multi.col.id]: m.modeId };
        const fs = bv.fontSize ? resolveRaw(bv.fontSize.id, modeFor) : st.fontSize;
        const lh = bv.lineHeight ? resolveRaw(bv.lineHeight.id, modeFor) : st.lineHeight.value;
        put(files[fileFor[multi.col.id][m.modeId]], name, make(r4(lh / fs)));
      }
    } else {
      const lh = st.lineHeight.unit === 'PIXELS' ? st.lineHeight.value / st.fontSize : (st.lineHeight.value || 120) / 100;
      put(typoBase, name, make(r4(lh)));
    }
  }
  if (Object.keys(typoBase).length) {
    files['tokens/typography.tokens.json'] = typoBase;
    resolver.sets.typography = { sources: [{ $ref: './tokens/typography.tokens.json' }] };
    resolver.resolutionOrder.splice(1, 0, { $ref: '#/sets/typography' });
  }

  // ---------- effect styles -> shadow tokens (placed in the mode file whose name appears in the style path) ----------
  for (const st of await figma.getLocalEffectStylesAsync()) {
    const parts = st.name.split('/');
    const shadows = st.effects.filter(e => e.type === 'DROP_SHADOW' || e.type === 'INNER_SHADOW');
    if (!shadows.length) continue;
    const value = shadows.map(e => ({
      color: { colorSpace: 'srgb', components: [r4(e.color.r), r4(e.color.g), r4(e.color.b)], alpha: r4(e.color.a) },
      offsetX: { value: e.offset.x, unit: 'px' }, offsetY: { value: e.offset.y, unit: 'px' },
      blur: { value: e.radius, unit: 'px' }, spread: { value: e.spread || 0, unit: 'px' },
      ...(e.type === 'INNER_SHADOW' ? { inset: true } : {})
    }));
    const token = { $type: 'shadow', $value: value.length === 1 ? value[0] : value };
    let placed = false;
    for (const col of collections) for (const m of col.modes) {
      const i = parts.indexOf(m.name);
      if (col.modes.length > 1 && i >= 0) { put(files[fileFor[col.id][m.modeId]], ['shadow', ...parts.slice(i + 1)].join('/'), token); placed = true; }
    }
    if (!placed) { files['tokens/typography.tokens.json'] = files['tokens/typography.tokens.json'] || {}; put(files['tokens/typography.tokens.json'], 'shadow/' + parts.slice(1).join('/'), token); }
  }

  const out = {};
  for (const p in files) out[p] = JSON.stringify(files[p], null, 2);
  out[slug(systemName || 'tokens') + '.resolver.json'] = JSON.stringify(resolver, null, 2);
  return out;
}


// Brew catalog — reads every published component and writes catalog.json for agents.
// Pass `roots` (component sets / components); the plugin finds them on all pages.
async function buildCatalog(roots, fileKey) {
  const vn = {};
  const vname = async id => { if (!(id in vn)) { const v = await figma.variables.getVariableByIdAsync(id); vn[id] = v ? v.name : null; } return vn[id]; };
  // Descriptions can arrive HTML-escaped, sometimes twice (&amp;#39;). Decode until nothing changes.
  const decodeOnce = s => s.replace(/&amp;/g, '&').replace(/&quot;/g, '"').replace(/&#39;/g, "'").replace(/&lt;/g, '<').replace(/&gt;/g, '>');
  const clean = s => { let a = s || '', b; do { b = a; a = decodeOnce(a); } while (a !== b); return a; };
  const group = t => t.startsWith('style:Shadow/') ? 'shadows' : t.startsWith('style:') ? 'textStyles' : t.split('/')[0];
  const out = [];
  for (const root of roots) {
    const owner = root.type === 'COMPONENT_SET' ? root : root;
    if (owner.parent && owner.parent.type === 'COMPONENT_SET') continue;
    if (/^Icon\//.test(owner.name)) continue;
    let page = owner; while (page && page.type !== 'PAGE') page = page.parent;

    // properties
    const props = [], slots = [];
    const defs = owner.componentPropertyDefinitions;
    for (const k in defs) {
      const d = defs[k], name = k.split('#')[0];
      if (d.type === 'SLOT') { slots.push(name); continue; }
      const p = { name, type: d.type.toLowerCase() };
      if (d.variantOptions) p.options = d.variantOptions;
      if (d.type !== 'INSTANCE_SWAP') p.default = d.defaultValue;
      props.push(p);
    }

    // tokens bound anywhere in the default variant
    const toks = new Set();
    const base = owner.type === 'COMPONENT_SET' ? owner.defaultVariant : owner;
    const own = []; (function walk(n) { own.push(n); if ('children' in n) for (const ch of n.children) { if (ch.type === 'INSTANCE') own.push(ch); else walk(ch); } })(base);
    for (const x of own) {
      const bv = x.boundVariables || {};
      for (const f in bv) for (const a of [].concat(bv[f])) if (a && a.id) { const n = await vname(a.id); if (n) toks.add(n); }
      for (const key of ['fills', 'strokes']) if (key in x && Array.isArray(x[key])) for (const p of x[key]) if (p.boundVariables && p.boundVariables.color) { const n = await vname(p.boundVariables.color.id); if (n) toks.add(n); }
      if (x.type === 'TEXT' && x.textStyleId && x.textStyleId !== figma.mixed) { const s = await figma.getStyleByIdAsync(x.textStyleId); if (s) toks.add('style:' + s.name); }
      if ('effectStyleId' in x && x.effectStyleId) { const s = await figma.getStyleByIdAsync(x.effectStyleId); if (s) toks.add('style:' + s.name); }
    }
    const tokens = {};
    for (const t of [...toks].sort()) {
      if (/^(font|dimension|duration|opacity|breakpoint)\//.test(t)) continue; // primitives come from text styles; agents never use them
      const val = t.replace(/^style:/, '').replace(/^Shadow\/[^/]+\//, 'shadow/'); const g = group(t); tokens[g] = tokens[g] || []; if (!tokens[g].includes(val)) tokens[g].push(val);
    }

    // description split into purpose and Flutter hint
    const desc = clean(owner.description);
    const flutterHint = (desc.match(/Flutter:\s*([^\n]+)/) || [])[1] || null;
    const purpose = desc.replace(/\n*Flutter:[^\n]*/g, '').trim();

    // the "Brands, platforms and scaling" table from the doc frame on the same page
    const guide = {};
    const sec = page && page.findOne(n => n.type === 'FRAME' && n.name === 'Brands, platforms and scaling');
    const tbl = sec && sec.findOne(n => n.type === 'FRAME' && n.name === 'table');
    if (tbl) for (const row of tbl.children) {
      const t = row.children.filter(c => c.type === 'TEXT');
      if (t.length === 2) guide[t[0].characters.toLowerCase().replace(/\s+/g, '_')] = t[1].characters;
    }

    out.push({
      name: owner.name.replace('Menu / Separator', 'Menu Separator').replace('Menu item', 'Menu Item'),
      purpose,
      notFor: guide.not_for || null,
      props, slots,
      tokens,
      platforms: { ios: guide.ios || null, android: guide.android || null, web: guide.web || null },
      brand: guide.brand || null,
      textScaling: guide.text_scaling || null,
      flutter: { proposal: flutterHint },
      figma: { node: owner.id, page: page ? page.name : null, url: `https://www.figma.com/design/${fileKey}/?node-id=${owner.id.replace(':', '-')}` }
    });
  }
  return out;
}

// ---------- plugin entry ----------
figma.showUI(__html__, { width: 420, height: 560, themeColors: true });
figma.ui.onmessage = async (msg) => {
  if (msg.type === 'export') {
    try {
      const files = await buildDTCG(msg.name || 'tokens');
      await figma.loadAllPagesAsync();
      const roots = figma.root.findAllWithCriteria({ types: ['COMPONENT_SET', 'COMPONENT'] })
        .filter(n => n.type === 'COMPONENT_SET' || n.parent.type !== 'COMPONENT_SET');
      // figma.fileKey is only set for private plugins, so the UI can pass the file link instead.
      const keyFromLink = (msg.link || '').match(/figma\.com\/(?:design|file)\/([A-Za-z0-9]+)/);
      const catalog = await buildCatalog(roots, figma.fileKey || (keyFromLink && keyFromLink[1]) || '');
      files['catalog.json'] = JSON.stringify({ system: msg.name || 'tokens', generatedFrom: 'Figma', components: catalog }, null, 2);
      figma.ui.postMessage({ type: 'files', files });
    } catch (e) {
      figma.ui.postMessage({ type: 'error', message: String(e && e.message || e) });
    }
  }
  if (msg.type === 'close') figma.closePlugin();
};
