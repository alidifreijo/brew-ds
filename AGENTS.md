# Brew — instructions for agents

Brew is one component library with two brands: **Crema** (Slow Pour, specialty coffee) and **Rooibos** (Rooibos & Co., tea). Read this file first. It is short on purpose: facts live in the files it points to, so read those instead of guessing.

## 1. Where the truth lives (read in this order)

1. `design-system/catalog.json`: every component, with its purpose, what it is **not** for, props, slots, the tokens it uses, platform notes and its Figma node. Generated from Figma by the Brew Token Exporter plugin, then `tools/catalog/merge_figma_export.py` adds what only the code knows (`flutter.status`, `widget`) and the atomic `level` from `catalog.levels.json`. **Never edit it by hand.**
2. `design-system/tokens/brew/brew.resolver.json`: the DTCG token sets and how to combine them (brand × theme × viewport × locale). Also generated from Figma.
3. `design-system/system/*.md`: composition and accessibility rules that the catalog cannot express.
4. Figma (file `yaqY7HO9KfYVS1HhA5ZsOV`) when you need to see something. Figma is the source of truth for design; code is the source of truth for behaviour.

## 2. Rules you never break

1. **Only semantic tokens in UI code.** Use `color/*` from Theme, and `spacing/*`, `radius/*`, `border/*`, `icon/*`, `size/*`, `motion/*`, `opacity/*` from Brand, plus the `typography/*` and `shadow/*` composites. Never primitives (`color/sand/500`, `dimension/16`), never raw values.
2. **Never hard-code a brand.** No "if Rooibos" in a component. A brand difference must be a token difference. If it can't be, stop and ask.
3. **Reuse before you build.** Look in the catalog first. If nothing fits, say so and propose a component; don't build one inline.
4. **Accessibility is not optional.** Every tappable thing is at least `size/tap-target` (48) and has an accessible name. Never colour alone. Text grows with the system text size: use min-heights, not fixed heights.
5. **One Ink (obsidian) action and one signal per view.**
6. **Respect "notFor".** If the catalog says a component is not for this job, use the alternative it names.
7. **RTL comes from the locale, not from mirrored copies.** Use start/end (`EdgeInsetsDirectional`), never left/right.

## 3. How to answer common requests

| Request | Do this |
|---|---|
| "Which component do I use for X?" | Skill `.ai/skills/find-component`. |
| "Build this screen" | Skill `.ai/skills/build-brew-ui`. |
| "Change a colour, radius or spacing" | Change it in **Figma**, re-export with the plugin, run `python3 tools/catalog/merge_figma_export.py <unzipped export>`, commit. Never fix a value only in code. |
| "Is the design system still good?" | Run the stress prompts in `evals/stress-prompts.md` and compare against the expected results. |

## 4. Status (December 2026)

- The Figma file, the catalog and the Brew tokens are current (v4, multi-brand).
- **There is no Flutter code yet.** The old v3 package was removed on purpose so the Flutter layer can be built from scratch on top of Brew (it's in git history before this commit if you need to compare). Every component is `designed`: it exists in Figma and in the catalog, not in code. Say so when asked to use one.
- `flutter.proposal` in the catalog is the widget API the design suggests (`BrewButton(...)`), not code that exists.
- When a widget is built in `packages/brew_ui/lib`, the next merge marks it `built` automatically.

## 5. Commits

Conventional Commits, scoped by layer: `tokens`, `catalog`, `button`, `card`, `docs`, `agents`, `checks`. A change to an export is always committed together with the Figma change that caused it, and the commit message names the Figma node.

## 6. Before you say "done"

```
python3 tools/tokens/check_resolver.py        # every token reference resolves
npm run ask -- components                      # the catalog still loads
# once packages/brew_ui exists: (cd packages/brew_ui && flutter analyze && flutter test)
```
If any of these fail, you are not done.
