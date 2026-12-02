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
