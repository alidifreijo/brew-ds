#!/usr/bin/env python3
"""Bring a Brew Token Exporter export into the repo.

Usage:  python3 tools/catalog/merge_figma_export.py <unzipped-export-folder>
        python3 tools/catalog/merge_figma_export.py --refresh   # after building a widget: only update code status

Figma knows the design: tokens, purpose, props, brand, platforms, text scaling.
The repo knows the code: is the widget built yet? This script joins the two.

1. Copies brew.resolver.json and tokens/ into design-system/tokens/brew/ (Figma wins).
2. Builds design-system/catalog.json from the exported catalog.json, then adds:
   - flutter.status / flutter.widget, by looking for the widget class (BrewX) in packages/*/lib
   - level (atom / molecule / organism), kept from design-system/catalog.levels.json
   - brands, themes, viewports, locales, read from the resolver
   - a Figma link for each component, if the export had no file key
"""
import html, json, os, re, shutil, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '../..'))
DS = os.path.join(ROOT, 'design-system')
FILE_KEY = 'yaqY7HO9KfYVS1HhA5ZsOV'

if len(sys.argv) < 2:
    sys.exit(__doc__)
REFRESH = sys.argv[1] == '--refresh'
dst = os.path.join(DS, 'tokens/brew')

if REFRESH:
    # Re-read the catalog already in the repo; keep tokens as they are.
    exp = json.load(open(os.path.join(DS, 'catalog.json')))
else:
    src = os.path.abspath(sys.argv[1])
    for need in ('brew.resolver.json', 'catalog.json', 'tokens'):
        if not os.path.exists(os.path.join(src, need)):
            sys.exit(f'Missing {need} in {src}. Unzip the plugin export and pass that folder.')
    # 1. tokens + resolver
    shutil.rmtree(os.path.join(dst, 'tokens'), ignore_errors=True)
    shutil.copytree(os.path.join(src, 'tokens'), os.path.join(dst, 'tokens'))
    shutil.copy(os.path.join(src, 'brew.resolver.json'), dst)
    # 2. catalog
    exp = json.load(open(os.path.join(src, 'catalog.json')))
resolver = json.load(open(os.path.join(dst, 'brew.resolver.json')))
levels = json.load(open(os.path.join(DS, 'catalog.levels.json')))
old = {}
old_path = os.path.join(DS, 'catalog.json')
if os.path.exists(old_path):
    old = json.load(open(old_path))

code = ''
for d, _, fs in os.walk(os.path.join(ROOT, 'packages')):
    if '/.dart_tool' in d or '/build' in d:
        continue
    code += ''.join(open(os.path.join(d, f)).read() for f in fs if f.endswith('.dart') and '/lib' in d)
classes = set(re.findall(r'\bclass\s+(\w+)', code))

def unescape(v):
    if isinstance(v, str):
        prev = None
        while prev != v:
            prev, v = v, html.unescape(v)
        return v
    if isinstance(v, dict):
        return {k: unescape(x) for k, x in v.items()}
    if isinstance(v, list):
        return [unescape(x) for x in v]
    return v

comps = []
for c in exp['components']:
    c = unescape(c)
    f = c.setdefault('flutter', {})
    # The widget the proposal is about: the one it starts with ("BrewButton(…)", "showBrewSheet(…)"),
    # else the first Brew widget it names ("Badge(…) or BrewBadge.count(2)" → BrewBadge).
    # BrewTokens and BrewTheme are the theme, never the component.
    proposal = f.get('proposal') or ''
    # (A leading legacy "Halo" prefix, e.g. showHaloSheet, still names the Brew widget.)
    head = re.match(r'\s*(?:show)?(?:Brew|Halo)([A-Z][A-Za-z0-9]*)', proposal)
    if head:
        widget = 'Brew' + head.group(1)
    else:
        m = next((x for x in re.finditer(r'\b(Brew[A-Z][A-Za-z0-9]*)', proposal) if x.group(1) not in ('BrewTokens', 'BrewTheme')), None)
        widget = m.group(1) if m else None
    built = bool(widget) and widget in classes
    f['status'] = 'built' if built else 'designed'
    f['widget'] = widget if built else None
    fig = c.setdefault('figma', {})
    if fig.get('node') and '/design//' in fig.get('url', '/design//'):
        fig['url'] = f"https://www.figma.com/design/{FILE_KEY}/?node-id={fig['node'].replace(':', '-')}"
    c['level'] = levels.get(c['name'], 'unknown')
    # The doc pages moved to the block format (Overview · Usage · Handoff). Until the exporter
    # reads them, keep the guide fields the repo already has instead of wiping them.
    prev = next((x for x in old.get('components', []) if x.get('name') == c['name']), {})
    for k in ('notFor', 'brand', 'textScaling'):
        if not c.get(k) and prev.get(k):
            c[k] = prev[k]
    if not any((c.get('platforms') or {}).values()) and prev.get('platforms'):
        c['platforms'] = prev['platforms']
    comps.append(c)

mods = resolver['modifiers']
catalog = {
    '$schema': old.get('$schema', './catalog.schema.json'),
    'system': exp.get('system', 'Brew'),
    'version': old.get('version', '4.0.0-dev'),
    'generatedFrom': f'Figma file {FILE_KEY} via the Brew Token Exporter plugin, merged with code status by tools/catalog/merge_figma_export.py',
    'brands': list(mods['brand']['contexts']),
    'themes': list(mods['theme']['contexts']),
    'viewports': list(mods['viewport']['contexts']),
    'locales': list(mods['locale']['contexts']),
    'tokens': 'design-system/tokens/brew/brew.resolver.json',
    'icons': old.get('icons', []),
    'components': comps,
}
json.dump(catalog, open(old_path, 'w'), indent=2, ensure_ascii=False)
built = [c['name'] for c in comps if c['flutter']['status'] == 'built']
unknown = [c['name'] for c in comps if c['level'] == 'unknown']
print(f'catalog.json: {len(comps)} components, {len(built)} built in Flutter ({", ".join(built)})')
if unknown:
    print('No level yet for:', ', '.join(unknown), '→ add them to design-system/catalog.levels.json')
