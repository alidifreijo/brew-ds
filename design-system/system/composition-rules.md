# Composition rules

Brew in ten rules, for both brands. Agents and people follow the same ones. Token names are the Brew names from `design-system/tokens/brew`.

1. **Soft before flat.** Surfaces are separated by light (`color/halo`, `shadow/float`), not by dark lines.
2. **Continuous corners.** Every surface is a squircle (like iOS `RoundedRectangle(style: .continuous)`); every control uses its brand's radius. Crema is round, Rooibos is crisp: never hard-code a radius, take it from the brand.
3. **Shapes nest.** Inner radius = outer radius − the stroke between them (`radius/xl` = `radius/2xl` − `border/lg`). Media touches the frame, no gap.
4. **Air is content.** Card body padding is `spacing/xl`; cards are `spacing/2xl` apart; page sections `layout/section-gap`.
5. **One accent.** `color/signal` appears at most once per view, as a line or a dot, always with text beside it. Never a fill.
6. **One dark mass per view.** `color/obsidian` is the Ink button, a chip or an object. Two Ink buttons on one screen is a bug.
7. **Text is ink.** Paragraphs in `color/ink`, `color/ink-muted` or `color/ink-subtle`. Never pure black, not even in shadows.
8. **Colours come from the Theme layer.** Components read semantic tokens (`color/ink`, `color/surface`…). Primitives (`color/sand/300`) and Brand roles (`color/primary/900`) are for the token files only. Status colours always as the pair `*-soft` background + `*-ink` text.
9. **Disabled is solid.** `color/surface-disabled` + `color/ink-disabled`. Never opacity on text: contrast would depend on what is behind.
10. **If a component does not exist, do not improvise one inline.** Propose it (see `AGENTS.md`).
