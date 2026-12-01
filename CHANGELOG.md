# Changelog

## 3.0.0 — 2026-11-30

### ⚠ Breaking changes
- **tokens:** Cappuccino (light) and Ristretto (dark) themes, synced from Figma (9d5d4bd)

## 2.1.0 — 2026-11-30

### Features
- **chip,menu:** HaloChip (6 tones, signal dot) and HaloMenu (squircle panel, nested items, keyboard, radio semantics) (d3d306e)

## 2.0.0 — 2026-11-30

### ⚠ Breaking changes
- re-found the system on Halo — tokens, components, docs and tooling follow the Halo style guide (9611129)
- **tokens:** 'soft' direction — neutral palette, pill controls, 32px squircle cards, elevation tokens replace borders (6459190)

### Features
- **tokens:** type scale 12/14/18 with generous leading; space.xxl for card padding and pill buttons (3fa9752)
- **tokens:** display face Inter Display; bundle Inter in widgetbook and tests (8a58083)

### Fixes
- **text-field:** Material ancestor inside the widget; Widgetbook host provides material_ui localizations (1bb8d2c)

### Internal
- **text-field:** document bounded-width requirement; bound Widgetbook use cases (6ed616c)

## 1.1.0 — 2026-11-30

### Features
- **text-field:** LagoonTextField with visible label, helper, error state exposed to assistive tech (a994b49)
- **tokens:** warm minimal palette — clay accent on paper neutrals, graphite dark mode (37f5793)

### Internal
- **card,toggle:** dark goldens (164059c)
- load Inter in flutter_test_config so goldens are legible (b755867)

## 1.0.0 — 2026-11-30

### ⚠ Breaking changes
- **tokens:** raise action.primary to lagoon.600 and danger/text.secondary one step darker (650625e)

### Features
- **widgetbook:** Widgetbook app with playgrounds, states, theme/viewport/text-scale addons (2a23ed2)
- **release:** changelog and semver from Conventional Commits (b38c471)
- **mcp:** stdio MCP server (6 tools) + ask CLI over tokens, components, rules and Figma map (f48f00e)
- **checks:** token-usage, component-reuse and accessibility checks with bad/good examples (8264d8e)
- **toggle:** LagoonToggle with required label, switch semantics, 48px row target (cc228fe)
- **card:** LagoonCard with header/body/actions slots; actions typed List<LagoonButton>, max 2 (ecb5fee)
- **button:** LagoonButton with 4 variants, 2 sizes, loading and disabled states (3f78c4b)
- **theme:** lagoon_ui package with generated LagoonTokens and lagoonTheme() (165b940)
- **tokens:** Style Dictionary build to Dart ThemeExtension, CSS vars and MCP JSON (9bc1385)
- **tokens:** DTCG 2025.10 primitives + semantic light/dark with usage extensions (21378b6)

### Internal
- **agents:** AGENTS.md, build-from-figma workflow, find-component / map-figma-to-code / validate-ds skills (3a6f853)
- **components:** metadata.json + usage.md for Button, Card, Toggle; figma-code-map; composition and a11y rules (f5f0b45)
- goldens + meetsGuideline (tap target, labeled, text contrast) for Button, Card, Toggle (16dfb9c)
- scaffold Lagoon DS repo (npm, README) (68635e6)

