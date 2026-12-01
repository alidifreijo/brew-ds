# Accessibility baseline (WCAG 2.2 AA)

Every brand × theme combination (Crema / Rooibos × Light / Dark) passes AA. These are the requirements every component meets in Figma today and must meet in code.

| Requirement | Target | Where it lives now | To enforce in code (not built yet) |
|---|---|---|---|
| Text contrast | ≥ 4.5:1 | Colour ramps: steps 500 apart pass AA; checked in all 4 combos | a contrast test per component and per combo |
| Non-text contrast | `color/line-control` ≥ 3:1 (WCAG 1.4.11) | token value, all 4 combos | same test |
| Tap target | ≥ 48 × 48 | `size/tap-target`, used as min-height | a tap-target test |
| Accessible name | every tappable thing | `label` is a required prop in the catalog | a labelled-target test |
| Role and state | button / switch / text field; enabled, toggled, busy, invalid | component docs in Figma | semantics tests |
| Focus | 2px gap (`focus/gap`), then a 2px ring in `color/focus-ring` | focus variants in Figma | drawn by each widget |
| Text scaling | works at 200% | min-height + hug; Playground test board | a 2.0 text-scale test |
| Motion | `motion/duration/*`, `motion/easing` per brand | Brand tokens | respect the OS "reduce motion" setting |

What stays below 3:1 is decorative on purpose: the halo ring, the hairline, the ghost fill and the shadow. They delimit nothing the user must identify to use the interface.

## Lessons kept from the first Flutter build (v3)
- **Label weight is 500, not 400.** Regular 14px text failed automated contrast sampling on light surfaces: anti-aliased strokes sample below 4.5:1.
- **Never opacity for disabled.** A 50% button over a grey canvas failed. Solid `surface-disabled` + `ink-disabled` pass and still look disabled.

## Reviewing a screen
1. Check it in both brands, both themes, at 200% text and in `ar-rtl`.
2. Automated tests, once the Flutter package exists.
3. TalkBack / VoiceOver once per feature anyway. Tests do not hear tone of voice.
