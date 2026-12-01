# Brew DS

**Brew** is a practice multi-brand design system: one component library, two brands.

- **Crema**: Slow Pour, specialty coffee. Round, soft, a 6px white ring.
- **Rooibos**: Rooibos & Co., tea. Crisp corners, thin strokes, garnet.

Each brand comes in Light and Dark, from mobile to desktop, in LTR and RTL. Figma is the source of truth for design. This repo holds what Figma exports, plus the layer agents use to read it.

**Flutter: tokens and theme are in place, components are next.** `packages/brew_ui` is generated from these tokens; see every token in `apps/gallery`. The earlier v3 package (`halo_ui`) was removed before this repo was published.

```
FIGMA (file yaqY7HO9KfYVS1HhA5ZsOV)
   │  Brew Token Exporter plugin  (tools/figma-plugin)
   ▼
export zip ──► python3 tools/catalog/merge_figma_export.py <unzipped>
   │
   ├─ design-system/tokens/brew/      DTCG 2025.10 + brew.resolver.json
   │     primitives → brand (crema|rooibos) → theme (light|dark) → viewport → locale
   │
   └─ design-system/catalog.json      24 components: purpose, notFor, props, slots,
                                      tokens, platforms, text scaling, Figma link,
                                      status (designed | built), level

AGENT LAYER
   AGENTS.md (CLAUDE.md points here)  rules, in priority order
   llms.txt                           index for any LLM
   .ai/skills/                        find-component · build-brew-ui
   evals/stress-prompts.md            10 prompts that try to break the system
   tools/mcp/server.mjs               MCP server: tokens, components, rules
```

## Commands

```
npm install
npm run tokens:check                                    # 36 combinations, 0 broken references
npm run ask -- tokens radius                            # a token in every brand × theme
npm run ask -- resolve rooibos dark desktop ar-rtl      # everything one screen gets
npm run ask -- components                               # the catalog, with level and status
npm run ask -- component "pick one of three options"    # find a component by need
```

Register the MCP server in Claude Code: `claude mcp add brew -- node tools/mcp/server.mjs`.

## Other files

- `design-system/CREMA.md`: the original style guide that Crema grew from.
- `design-system/system/`: composition and accessibility rules the catalog can't express.
- `design-system/catalog.levels.json`: atom / molecule / organism for each component (repo-side, not in Figma).
- Lowercase `color/halo` is a token (the white ring), not the old brand name.
