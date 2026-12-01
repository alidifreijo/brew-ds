# Brew Token Exporter (Figma plugin)

Exports from the open Figma file:
- DTCG 2025.10 tokens: one file per collection and mode, plus `brew.resolver.json` → unzip into `design-system/tokens/brew/`
- `catalog.json`: every component, with purpose, notFor, props, slots, tokens used, platform notes and Figma node → copy to `design-system/catalog.json`

Install once (Figma desktop): Plugins → Development → Import plugin from manifest… → this folder's `manifest.json`.
Run: Plugins → Development → Brew Token Exporter. Type the system name (`Brew`), paste the Figma file link (so catalog.json gets working node links), then Export.

Then, from the repo root:

```
python3 tools/catalog/merge_figma_export.py ~/Downloads/brew-tokens   # the unzipped export
python3 tools/tokens/check_resolver.py                                # 36 combinations, 0 broken refs
```

Note: Figma escapes quotes in component descriptions (`'` → `&#39;`). The plugin decodes them. If you edit descriptions with a script, decode before writing back, or the escaping stacks up.
Then: `python3 tools/tokens/check_resolver.py` and commit the exports together with a note about the Figma change.
