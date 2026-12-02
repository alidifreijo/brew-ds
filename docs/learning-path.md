# Brew — learning path

The route we followed to build Brew, one chapter at a time. When a chapter closes, it gets documented in Figma. Each entry: what we did, the key idea, and the one sentence to say in an interview.

## The whole pipeline

```mermaid
flowchart TD
  F["Figma<br/>variables, components, docs"] --> P["Brew Token Exporter plugin<br/>DTCG tokens + catalog"]
  P --> R["brew-ds repo on GitHub<br/>branches, PRs, agent layer"]
  R --> CI["CI robot<br/>checks every PR"]
  R --> G["Flutter generator<br/>JSON → Dart"]
  G --> A["Flutter gallery<br/>2 brands, 2 themes, 3 languages"]
```

| # | Chapter | Status | In Figma |
|---|---|---|---|
| 1 | Token architecture | done | partly (Tokens page) |
| 2 | Multi-brand: Crema + Rooibos | done | partly |
| 3 | Colour ramps with even luminance | done | yes (Colour ramps board) |
| 4 | Component documentation | done | yes (doc frames) |
| 5 | Accessibility and platform best practices | done | partly |
| 6 | DTCG export and the resolver | done | no |
| 7 | Our own Figma plugin | done | no |
| 8 | The agent layer | done | no |
| 9 | First real export, Halo → Crema | done | no |
| 10 | Repo on GitHub: PRs, CI, issues, changelog | done | no |
| 11 | Ways of working: 1 designer + 4 devs, 2 products live | discussed | no |
| 12 | Flutter from scratch | in progress (phases 1–2 built) | yes (story page) |

---

## 1. Token architecture
- **What:** five collections. Primitives (raw values, hidden) → Brand (Crema | Rooibos) → Theme (Light | Dark). Viewport (mobile | tablet | desktop) and Locale (en, es, ar) sit on the side and alias Primitives.
- **Key idea:** each layer answers one question. Primitives: what values exist? Brand: which ones does this brand pick? Theme: what does each role mean in light or dark? Components only read the last layer.
- **Naming:** t-shirt sizes (`spacing/xs…4xl`, `radius/2xs…2xl`) for semantic scales; numbers (`dimension/16`) only in primitives.
- **Say it:** "Components never know the brand. A brand difference is always a token difference."

## 2. Multi-brand
- **What:** we invented Rooibos (tea): garnet, crisp corners, thinner strokes, snappier motion. Same components, different Brand mode.
- **Key idea:** if you need an `if (brand == rooibos)` in a component, the token architecture is missing a token.

## 3. Colour ramps
- **What:** every ramp step has the same luminance across hues (the USWDS "magic number" idea). Step 500 passes AA on white, 50–400 pass AA on black, and any two steps 500 apart pass AA.
- **Say it:** "Accessibility is built into the ramp, so designers pick by step number, not by eye."

## 4. Component documentation
- **What:** a doc frame per component: anatomy, variants, states, do/don't, **notFor**, a brand × theme matrix, a platforms table (iOS / Android / Web), text scaling, and a Flutter proposal.
- **Key idea:** "notFor" is the most useful line: it sends people (and agents) to the right component.

## 5. Accessibility and platform best practices
- **What:** a raw-value audit; new token families (motion, opacity, icon, focus); the focus ring (2px gap + 2px ring); text scaling to 200% using min-height + hug instead of fixed heights.
- **Lesson:** fixed heights break at 200%; the tab bar needs a Large Content Viewer pattern.

## 6. DTCG export and the resolver
- **What:** tokens exported in the W3C DTCG 2025.10 format: `$type`, `$value`, aliases as `{a.b}`, composites (typography, shadow). The resolver file says which files to combine for each brand × theme × viewport × locale (36 combinations).
- **Say it:** "One JSON standard, any platform: Flutter, web, iOS read the same source."

## 7. Our own Figma plugin
- **What:** Brew Token Exporter, built on the Figma Plugin API. Reads variables, text and effect styles, and components; writes the DTCG files plus `catalog.json`; downloads a zip.
- **Install:** Figma desktop → Plugins → Development → Import plugin from manifest.
- **Lesson:** Figma escapes quotes in descriptions (`&#39;`); scripts must decode before writing back, or escaping stacks up.

## 8. The agent layer
- **What:** AGENTS.md (rules in priority order), `catalog.json` (machine-readable components), skills (find-component, build-brew-ui), `llms.txt`, stress prompts (try to break the system), an MCP server agents can query.
- **Say it:** "Agents shouldn't guess. The system tells them what exists, what it's for and what it's not for."

## 9. First real export, Halo → Crema
- **What:** renamed the coffee brand everywhere; imported the first export made by the plugin; compared it with the script-generated files (166 identical, 0 real value changes).
- **Key idea:** Figma owns design facts, the repo owns code facts (built or not), and `merge_figma_export.py` joins them.

## 10. Repo on GitHub
- **What:** private repo `alidifreijo/brew-ds`, managed 100% from the browser (work laptop: no installs, no shared credentials). Normal web upload skips hidden folders, so `.github`, `.ai` and `.gitignore` went in through github.dev (press `.` in the repo).
- **Flow:** branch → change → PR (the template asks what, type, Figma, checklist) → CI check → squash and merge → delete the branch.
- **CI:** GitHub Actions runs `checks.yml` on every PR: tokens resolve in 36 combinations, every component has a level, the MCP knowledge loads.
- **Protection:** ruleset "protect main": PR required, status check `tokens-and-catalog` required, no deletions, no force pushes. Required approvals: 0 alone; 1 + CODEOWNERS in a team. Required checks: `tokens-and-catalog` and `flutter`. **Limit:** on a private repo of a free personal account GitHub stores rulesets but does not enforce them (needs Pro, Team or Enterprise, or a public repo). In a company plan, a red check blocks the merge.
- **Squash and merge:** one PR = one commit on `main`. The PR title must follow Conventional Commits (`docs:`, `feat(tokens):`…) because the changelog is generated from it. After a squash, the old branch looks "ahead": normal, safe to delete.
- **Changelog vs backlog:** the changelog lives in the repo, generated from commit messages; the backlog lives in GitHub Issues + Projects (or Jira), not in the repo.
- **Say it:** "main is protected: every change is a PR that a robot has checked and someone has reviewed."

## 11. Ways of working (scenario: 1 designer + 4 devs, 2 products live)
- **Roles:** DS lead (Figma, tokens, triage), 2 component devs, 1 platform dev (tokens pipeline, CI, releases), 1 rotating support dev. A "DS champion" in each product.
- **Rituals:** weekly triage, component lifecycle (proposed → designed → in dev → beta → stable → deprecated), design–dev pairing per component, release every 2 weeks, majors at most once a quarter, monthly demo.
- **Say it:** "With products in production, the design system is a product: it has users, versions, support and metrics."

## 12. Flutter from scratch
- **12.1 Package:** `packages/brew_ui`, an empty Flutter package. Apps install it as a dependency instead of copying widgets.
- **12.2 Generator:** `npm run tokens:flutter` reads `brew.resolver.json` and writes `brew_tokens.g.dart`. One Dart class per axis of the resolver:
  - `BrewTokens` (brand × theme, 4 instances): colours, spacing, radius, border, motion, opacity, shadows. A Flutter `ThemeExtension`, so it travels with the theme and animates between themes (`lerp`).
  - `BrewViewport` (3): grid, max width, section gap; `forWidth()` picks one from the window width.
  - `BrewLocale` (3): font family, text direction, tracking.
  - `BrewTypography` (viewport × locale, 9): the six text styles fully resolved.
- **12.3 Theme:** `brewTheme(brand:, mode:, typography:)` returns `ThemeData` with `BrewTokens` inside and Material colours filled from the same tokens. In a widget: `context.brew.radiusMd`.
- **12.4 Gallery:** `apps/gallery`, a Flutter web app with controls for brand, theme, language and text size. Run it with `flutter run -d web-server --web-port 8080 --web-hostname 0.0.0.0` (opens on port 8080 in Codespaces).
- **Tests:** WCAG contrast in all 4 brand × theme combos, Crema round vs Rooibos crisp, breakpoints, Arabic RTL with its own font and no tracking.
- **CI:** a new `flutter` job checks the generated file is up to date, then runs analyze and test.
- **Key idea:** the Dart file is generated, never written by hand. Change a token in Figma → export → `npm run tokens:flutter` → PR. Same pipeline, new platform.
- **Say it:** "Our Flutter theme is generated from the same DTCG files as everything else. A brand is a ThemeExtension instance; components never know which brand they're in."
- **12.5 BrewButton:** the first component, built straight from its catalog entry (purpose, variants, states, platforms, text scaling).
  - Anatomy → code: Variant (Soft | Ink | Ghost) and Tone (Danger) become parameters; State is not a parameter, it comes from interaction (hover, pressed, focus) or `onPressed: null` (disabled).
  - Every value is a token: `radius/full`, `size/tap-target`, `spacing/xl`, `motion/duration/fast`, `opacity/pressed`, `focus/gap` + `focus/outer`.
  - Accessibility: semantics (button, label, enabled), keyboard (Tab, Enter, Space), 48 minimum, grows at 200% text, icon mirrors in RTL, haptics on iOS.
  - Tests (13): golden images in the 4 brand × theme combos, Flutter's accessibility guidelines (tap target, labels, text contrast) in the 4 combos, tap, keyboard, screen reader, 200%, RTL.
  - The tests caught a real bug: the button stretched to fill its parent. Fixed before anyone saw it.
  - `merge_figma_export.py --refresh` flips Button to `built` in the catalog, so agents know it exists.
  - **Say it:** "A Figma variant becomes a parameter; a Figma state becomes behaviour. Golden tests in every brand and theme catch visual regressions; Flutter's accessibility guidelines run as tests."
- **12.6 The designer loop, then two more components:**
  - The spinner bug fixed the right way: a new Brand token `icon/stroke` created in Figma, exported with the plugin, merged, regenerated, its own PR (type Tokens). Then the widget uses it.
  - BrewToggle (instant on/off, whole row tappable, switch keeps its size at 200%, moves left in RTL) and BrewIconButton (required label = screen-reader name + tooltip on Android/web, 48 or 40).
  - BrewFocusRing extracted: one focus ring for every interactive component.
  - **Say it:** "The fix started in Figma, not in code. A token for its meaning, decided by design, shipped through the same pipeline."
- **12.7 Phases 1 and 2 in one batch:** Text Button, Chip, Badge, Checkbox (+ Group), Radio (+ Group), Field. 91 tests.
  - Shared test helpers: every component gets the same goldens and accessibility guidelines in the 4 combos, so a new component costs one line per check.
  - Lesson: Flutter's contrast guideline samples pixels. On 12px chip text and on a node that spans several backgrounds it reports false failures. The fix is not to lower the bar: chip contrast is tested from the tokens, and the field's accessible node is narrowed to the input itself.
  - Delivered as one batch + one command (apply.sh): the developer part of the loop is automated; the lead part (review the PR and the gallery) stays human.
- **12.8 Phases 3 and 4: the complex ones.** Card, List Item + Group, Quantity Stepper, Menu, Tab Bar, Nav Link, Top Bar, Bottom Sheet, Dialog. 148 tests. All 24 catalog components are now `built`.
  - What changes with complex components:
    - **Slots** (Card, List Item, Top Bar): the component owns the layout and the tokens; the consumer passes widgets in. Fewer variants, more composition.
    - **State with announcements** (Quantity Stepper): one adjustable control for screen readers ("Bags, 2", swipe to change), arrow keys, − disabled at the minimum.
    - **"Current" item** (Tab Bar, Nav Link): selected semantics, the signal line, order reversed in RTL, safe area.
    - **Overlays** (Menu, Sheet, Dialog): focus trap, Esc / back / tap outside, focus returns to the trigger. We don't rebuild that: MenuAnchor, showModalBottomSheet and showDialog already do it; Brew gives them the skin (scrim at `opacity/scrim`, halo, radius).
    - **Adaptive by breakpoint:** `BrewSheet.show()` opens a sheet on mobile and tablet and a dialog on desktop. One call for the product team.
  - The designer changed the Card in Figma (media rounded on all four corners, lede with a hairline): code and Figma description updated in the same PR, with a test that checks the media radius.
  - Test helper fix: `host()` now keeps the real screen size, so breakpoint logic can be tested (mobile gets a sheet, desktop a dialog).
  - Every component has a dartdoc with anatomy, the spec it comes from and a usage example; the Figma description ends with the same Flutter API.
  - **Say it:** "For complex components the design system's job is the skin and the rules, not re-implementing focus management. Use the platform's accessible primitives, then test the behaviour, not just the pixels."
- **Next:** screens (patterns) built only from the library, and Code Connect so Figma Dev Mode shows the real widget.

## 13. Living documentation: Widgetbook

- **13.0 Structure first.** Two references analysed: Vibe (monday.com, a Storybook for developers) and Sigma (an editorial, Figma-first showcase). Brew takes Vibe's tooling and Sigma's page. Target structure and Flutter constraints: [`docs/widgetbook-structure.md`](widgetbook-structure.md).
  - **Say it:** "Storybook answers 'how do I use it'; a showcase answers 'why does it exist'. A good DS doc does both on one page, and in Flutter the doc page is itself a widget, so it renders in the real brand."

---

## Interview toolbox

Small, concrete things to show you've run a design system day to day.

### GitHub: filter pull requests like a lead
In the **Pull requests** tab search box:
- `is:pr is:merged`: everything that went into `main`.
- `is:pr is:open review-requested:@me`: what's waiting for your review (with CODEOWNERS, in a team).
- `is:pr label:tokens`: only token changes, if PRs are labelled.
- **Insights → Pulse**: the week at a glance (PRs opened and merged, issues, contributors). Good for a weekly team sync.

- **13.1 First Widgetbook (`apps/widgetbook`).** Shell themed in Crema; sidebar Welcome · Getting started · Catalog · Foundations · Components grouped by purpose; every component has Docs + Playground.
  - **One Brew addon** with brand, theme and language (12 combos) instead of a dropdown of 12 theme names; inside the viewport addon so the type scale follows the screen.
  - **The doc page fills itself:** purpose, not for, platform and brand notes, text size, props, tokens and Figma link come from `catalog.json`; the snippet comes from the dartdoc. Hand-written parts (philosophy, anatomy, variants, do/don't, in context) are optional, so a new component starts with a useful page.
  - **How much of Widgetbook's look do we control?** Our pages: all of it (they are Brew widgets). The shell (sidebar, toolbar, knobs panel): its theme, fonts and colours (`lightTheme` / `darkTheme`), the header and the home page; not its layout. Two Material libraries meet here: the shell uses `flutter/material`, Brew uses `material_ui`.
  - **Publishing:** a workflow builds it on every merge and keeps it as an artifact; GitHub Pages needs a public repo or a paid plan.
  - **Say it:** "The docs are generated from the same sources as the product: Figma for intent, the code for usage. Nobody writes the same sentence twice, so docs don't drift."
- **13.2 Making it a real handbook.** All 24 components, each with philosophy, anatomy, variants, states, do/don't pairs, accessibility, and **tips split for designers and for developers**. New pages: Principles, Elevation, Motion (play it in both brands), Accessibility (what CI checks vs what design checks), Contributing (the loop and the definition of done), Working together (habits that save a review round), and Patterns (Shop and Cart built only from Brew, responsive across viewports).
  - **Say it:** "A good DS doc answers three people at once: the designer (when and why), the developer (how, with code that cannot go stale) and the reviewer (what done looks like)."

