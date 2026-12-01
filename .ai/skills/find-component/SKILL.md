---
name: find-component
description: Pick the right Brew component for a UI need from the catalog, not from memory. Use when someone asks "what do I use for…", "is there a component for…", or before building anything new.
---

# find-component

1. Read `design-system/catalog.json` (or call the MCP tool `list_components`).
2. Match the need against each component's `purpose`. Then read `notFor`: it often names the right alternative.
3. Check `flutter.status`. `built` means it exists in `packages/brew_ui`; `designed` means it exists in Figma only, so say that the code still has to be written.
4. Answer with the component name, a one-line reason, the closest alternative you rejected and why, and the Figma link (`figma.url`).
5. If nothing fits, say so plainly and propose a new component (name, purpose, notFor). Never suggest building it inline.

Example: "an on/off for roast-day reminders" → **Toggle** (applies instantly). Rejected **Checkbox**: its `notFor` says settings that apply instantly use Toggle, and a Checkbox needs a Save button.
