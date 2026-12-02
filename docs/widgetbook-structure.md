# Brew Widgetbook: target structure

Chapter 13 of the learning path. How we want Brew's living documentation to look in
Widgetbook (the Storybook of Flutter), based on two references:

- **Vibe** (monday.com), vibe.monday.com: a Storybook for a large React library.
- **Sigma Design System 3**, thesigma.co/designsystem-library: an editorial, Figma-first showcase.

## 1. What each reference does well

| | Vibe (monday.com) | Sigma |
|---|---|---|
| Purpose | Developer reference + sandbox | Designer showcase, a page per component |
| Sidebar | Welcome · Getting started · Catalog · MCP · Playground · Changelog · Migration guide · Contributing, then Foundations · Components · Layout · Text · Theming · Accessibility · Hooks | Foundation (8), then Components **grouped by purpose**: Menu and actions · Selection and input · Navigation and search · Presentation · Status · Content · Layout and organization |
| Component order | Alphabetical (68 components) | By purpose, each group has its own landing grid |
| Page template | Title + one-line purpose · live preview + Show code · Import · Props table (with controls) · Usage · Accessibility · Variants · Do's and Don'ts (visual pairs) · Use cases and examples · Related components · Feedback | Title + one-liner · big hero preview · Philosophy (coloured card, 3 beliefs) · Anatomy (callouts) · Variants (one big card per variant + caption) · States · Material · Usage tips (Dos / Don'ts) · Real-world example (phone mockup) |
| Toolbar | Theme (light/dark/black) · Rebrand toggle · zoom · viewport · vision simulator · measure · outlines | none (static site) |
| Panels per story | Accessibility (axe: violations / passes) · Controls · Actions · Playground (live JSX) · Visual tests · Code | none |
| Catalog | Grid of cards: live thumbnail + name + one-liner | Category landing = grid of cards |
| Foundations | Colors split into Semantic / Background / Text / Border / Content; Spacing with sizes and usage examples; UX writing handbook | Each foundation also has Philosophy, Anatomy, Variants, Usage tips. Colours listed with light and dark value side by side |

**Take from Vibe:** the tooling (theme toolbar, controls, accessibility panel, catalog,
related components, changelog, contributing) and visual Do/Don't pairs.
**Take from Sigma:** grouping by purpose, the editorial page (philosophy, anatomy,
one card per variant) and a real-world example in a screen.

## 2. Flutter / Widgetbook: what changes

| Storybook gives you | In Widgetbook | Our answer |
|---|---|---|
| MDX docs pages | No MDX. Everything is a widget | A `BrewDocPage` widget template; docs render in the real brand theme, which is a plus |
| Show code, auto | Not automatic | Snippet = the ```dart example in each component's dartdoc (one source of truth, extracted by a script) |
| Controls from props | Knobs, declared by hand | Knobs in a "Playground" use case per component |
| Stories | Use cases (`@UseCase` + generator) | Named use cases only for what knobs can't express (slots, long content, RTL) |
| Toolbar addons | Addons | Brand × Theme, Viewport/device, Locale (en/es/ar), Text scale, Grid, Inspector, Accessibility |
| a11y panel (axe) | AccessibilityAddon, lighter | Plus our guideline tests in CI and the semantics debugger |
| Visual tests (Chromatic) | Not built in | Golden tests already run in CI |
| DOM: select text, Ctrl+F, SEO | Canvas rendering: no text selection or find in page | Sidebar search; keep docs short; deep links by URL |
| Light first load | Heavier first load (Flutter web) | Acceptable for an internal tool; host on GitHub Pages |

## 3. Brew Widgetbook tree

```
Brew
├─ Welcome                    What Brew is, two brands, how to read this
├─ Getting started            brewTheme(), context.brew, install
├─ Catalog                    Grid: live thumbnail · name · one-liner · status (built / designed)
├─ Changelog                  From brew_ui/CHANGELOG.md
├─ How we work
│  ├─ Contributing            Figma → export → PR → review, definition of done
│  └─ Working together        Tips for designers and developers
├─ Foundations
│  ├─ Principles              Calm · concentric squircles · one accent
│  ├─ Colour                  Theme roles: surface / ink / line / status, light and dark side by side
│  ├─ Typography              Per viewport and locale (Arabic)
│  ├─ Spacing
│  ├─ Radius and shape        Concentric rule: inner = outer − padding
│  ├─ Elevation
│  ├─ Motion
│  ├─ Iconography             icon/stroke per brand
│  ├─ Layout                  Viewports, grid, breakpoints
│  ├─ Accessibility           Targets, contrast, focus, screen readers, RTL
│  └─ Writing                 en / es / ar tone
├─ Components (by purpose, not alphabetical)
│  ├─ Actions                 Button · Text Button · Icon Button · Menu
│  ├─ Selection and input     Checkbox · Radio · Toggle · Field · Quantity Stepper
│  ├─ Status                  Badge · Chip
│  ├─ Content and layout      Card · List
│  ├─ Navigation              Tab Bar · Top Bar · Nav Link
│  └─ Overlays                Sheet · Dialog
└─ Patterns
   ├─ Product page
   ├─ Cart
   └─ Checkout
```

Each group has a landing page: a grid of its components, like Sigma.

## 4. Component page template

Every component folder has three kinds of entries:

1. **Docs** (one `BrewDocPage`), in this order:
   1. Header: name, one-line purpose, status chip (built · version), links to Figma and to the code
   2. Hero: a big live preview
   3. Philosophy: three beliefs (Sigma)
   4. Anatomy: numbered callouts on the component
   5. Variants: one card per variant, with a caption
   6. States: default, hover, focus, pressed, disabled, loading (where they apply)
   7. Usage: Do / Don't in visual pairs (Vibe)
   8. Accessibility: semantics, keyboard, screen reader, target size, RTL
   9. Platform notes: iOS / Android / web differences
   10. Tips: for designers / for developers
   11. Code: the usage snippet from the dartdoc
   12. Props and tokens (from the catalog)
   13. In context: the component inside a real Brew screen (Sigma)
   14. Related components (Vibe)
2. **Playground**: all props as knobs.
3. **Named use cases**, only when knobs can't express them (Card without media, Sheet with long content, Menu with danger items…).

## 5. Global addons (toolbar)

Brand (Crema / Rooibos) · Theme (light / dark) · Viewport (mobile / tablet / desktop) ·
Locale (en / es / ar-RTL) · Text scale (100 / 130 / 200 %) · Grid overlay · Inspector · Accessibility.

## 6. Repo

```
apps/widgetbook/
  lib/main.dart               Widgetbook.material + addons
  lib/docs/brew_doc_page.dart The page template (sections 1–12)
  lib/foundations/…
  lib/components/<group>/<component>.dart  @UseCase annotations
  lib/main.directories.g.dart generated by widgetbook_generator
.github/workflows/widgetbook.yml  build web on merge to main → GitHub Pages
```
