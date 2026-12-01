# First backlog

Create one GitHub issue per line, then delete this file. The backlog lives in Issues + a Project board, not in the repo.

## Foundations
- [Flutter] Create packages/brew_ui and a token generator that reads brew.resolver.json → one ThemeExtension per brand × theme
- [Flutter] Viewport tokens through LayoutBuilder breakpoints; locale through Directionality
- [Flutter] Golden tests for every component in the 4 brand × theme combos, plus 200% text and ar-rtl
- [Docs] Widgetbook deployed on every merge to main
- [Release] Publish brew_ui with a version; first release 4.0.0

## Components (order = what both products use most)
- [Flutter] Button · Icon Button · Text Button
- [Flutter] Field · Toggle · Checkbox (+ Group) · Radio (+ Group)
- [Flutter] Card · List Item (+ Group) · Chip · Badge
- [Flutter] Menu · Tab Bar · Top Bar · Nav Link · Sheet / Dialog · Quantity Stepper

## Known gaps
- [Bug] Chip is 28 high; the 48 hit area is documented but not enforced
- [Figma] Rename the file to "Brew — Design System"
- [Figma] Tab bar labels collide at 200% text: decide the Large Content Viewer pattern
