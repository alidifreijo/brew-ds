## 0.7.0

- **Breaking:** `BrewTextButton.trailingIcon` is now `icon` + `iconAlignment` (default `IconAlignment.end`).
- `BrewButton` gets `iconAlignment` (default `IconAlignment.start`). One Figma property, one parameter: Icon position = None · Start · End.
- Start and end are logical sides: the icon flips with the text in Arabic. Arrows and chevrons go at the end (Menu trigger included).
- Figma: Button and Text Button use the `Icon position` variant instead of the Icon / Trailing icon booleans. Every icon follows its label colour in every variant.

## 0.6.1

- Danger is now a true alert red, separate from the brand terracotta. New primitive ramp `color/red/50–900`.
- `danger/200` is renamed `danger/300`. Danger ink: red/700 `#A31A12` in light, red/300 `#FF8F82` in dark. AA on canvas, surface, halo and danger-soft in both brands.
- Goldens updated for button, text button, chip and field.

## 0.6.0

- BrewCard, BrewListItem + BrewListGroup, BrewQuantityStepper, BrewMenu (+ BrewMenuItem, separator), BrewTabBar (+ BrewTabItem), BrewNavLink, BrewTopBar, BrewSheet and BrewDialog.
- `BrewSheet.show()` opens a bottom sheet on mobile and tablet and a dialog on desktop.
- Card follows the latest Figma: media rounded on all four corners (radius/xl), lede with a border/sm hairline.
- Overlays build on Flutter's MenuAnchor, showModalBottomSheet and showDialog for focus, Esc and back; Brew provides the skin.
- Test helpers: `host()` keeps the real screen size; `accessibility(contrast: false)` for components whose text contrast is checked from the tokens.

## 0.5.0

- BrewTextButton, BrewChip, BrewBadge (+ BrewBadged), BrewCheckbox (+ Group), BrewRadio (+ Group), BrewTextField.
- Shared test helpers: goldens and accessibility guidelines in the 4 brand × theme combos for every component.
- Chip contrast is checked from the tokens: pixel sampling is unreliable on 12px text.

## 0.4.0

- BrewToggle and BrewIconButton, with golden and accessibility tests in the 4 brand × theme combos.
- BrewFocusRing shared by every interactive component.
- Fix: the BrewButton loading spinner uses icon/stroke (it used border/md, 1px in Rooibos).

## 0.3.0

- BrewButton: Soft, Ink and Ghost; Danger; disabled and loading; hover lift, pressed fill, focus ring, keyboard, semantics, haptics on iOS.
- Golden images in the 4 brand × theme combos.

## 0.2.0

- Generated tokens (BrewTokens, BrewViewport, BrewLocale, BrewTypography) and brewTheme().
- Inter bundled.

## 0.1.0

- Empty package skeleton.
