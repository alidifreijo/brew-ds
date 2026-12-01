## What changes

<!-- One or two lines. -->

## Type

- [ ] Tokens (exported from Figma with the Brew Token Exporter)
- [ ] Catalog / component docs (exported from Figma)
- [ ] Agent layer (AGENTS.md, skills, evals, MCP)
- [ ] Code (Flutter)

## Figma

<!-- Link to the frame or node that caused this change. Exports always come with their Figma change. -->

## Checklist

- [ ] Checked in both brands (Crema, Rooibos) and both themes (Light, Dark)
- [ ] Works at 200% text and in `ar-rtl`, if it touches a component
- [ ] `python3 tools/tokens/check_resolver.py` passes
- [ ] Breaking change? Commit message uses `!` (e.g. `feat(tokens)!:`) so the version bumps
