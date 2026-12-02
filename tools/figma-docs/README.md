# Figma doc builder

`builder.js` draws a component's doc page in Figma in the block format
(1 · What it is, 2 · How to use it, 3 · How to build it). It is stored in the
Figma file (shared plugin data `brew/docLib`) and each page's content in
`brew/spec:<Page>`, so a page can be rebuilt with one call.

- Content shared with Widgetbook lives in `design-system/docs/component-docs.json`
  (use it for, use something else for, Figma → Flutter, edge cases, in code).
- Tokens are not written by hand: the builder reads every variable and style the
  component uses, straight from the component.
- After a component changes in Figma, rebuild its page and run
  `python3 tools/widgetbook/build_docs_data.py`.
