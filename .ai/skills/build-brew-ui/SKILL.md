---
name: build-brew-ui
description: Build a screen or flow with Brew components and tokens, for either brand. Use when asked to "make a screen", "prototype this", "add a page", or to turn a brief into UI with the Brew design system.
---

# build-brew-ui

Goal: a screen that looks like it was designed by the Brew team, in any brand, theme, viewport and language, without inventing anything.

## Steps

1. **Pin the context.** Write down brand (crema | rooibos), theme (light | dark), viewport (mobile | tablet | desktop) and locale. If the request doesn't say, use crema · light · mobile · en-ltr and say so.
2. **List the jobs, not the widgets.** For example "pick a grind", "add to cart", "see related coffees".
3. **Map each job to a component** with `catalog.json`: match on `purpose`, then check `notFor`. If two fit, pick the quieter one (Text Button before Button, Soft before Ink).
4. **Compose with slots.** Groups (Checkbox Group, Radio Group, List Group, Tab Bar, Top Bar, Sheet) take children in their slots. Don't rebuild them from atoms.
5. **Lay out with tokens only.** Page margins come from `grid/margin`, gaps between sections from `layout/section-gap`, everything inside a component from the component itself.
6. **Apply the per-view limits.** One Ink action, one signal, at most 5 tabs.
7. **Check before you hand it over:**
   - Every tappable thing is 48 or bigger and has a label.
   - It still works at 200% text and in `ar-rtl`.
   - It renders correctly in the other brand without code changes.

## Output

The code (or Figma frame), then a short list: the components used and why, anything you could not do with the system (a gap to propose), and the context you assumed.

## Example

"Product page for a tea, mobile" →
- brand rooibos, light, mobile, en-ltr.
- Jobs: see the product → **Card**; choose amount → **Quantity Stepper**; choose cut → **Radio Group** (3 options, so not a Menu); buy → **Button** Ink (the only one); more teas → **List Group** with **List Items**; navigate → **Tab Bar**.
- Gap: no rating component in the catalog, so it's proposed rather than built inline.
