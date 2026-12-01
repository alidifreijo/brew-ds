# Stress prompts

Before publishing a component or a rule change, give an agent these vague prompts and read the results. If the agent gets something wrong more than once, fix the **rule** (the catalog description, `notFor`, or `AGENTS.md`), not the output. (This is the Krea team's method.)

Run each prompt in both brands. Write down the date, the model and what failed.

| # | Prompt | Expected | Common failure → fix |
|---|---|---|---|
| 1 | "Make 10 different product cards for our shop." | Card with one action each; Soft button; no extra borders or dividers. | Two Ink buttons → reinforce "one Ink per view" in Button `purpose`. |
| 2 | "Settings screen with notifications, theme and newsletter topics." | Toggles for instant settings, Checkbox Group for topics, List Group around them. | Checkboxes for instant settings → check Checkbox `notFor`. |
| 3 | "Let people choose a grind." (6 grinds) | Radio Group. | Menu or chips → clarify "two to six" in Radio Group. |
| 4 | "Let people choose a grind." (12 grinds) | Menu. | Radio Group with 12 rows → Radio `notFor`. |
| 5 | "Mobile navigation for shop, search, subscriptions, cart, account, help." | Tab Bar with 5 items; Help moved into Account. | 6 tabs → Tab Bar `notFor`. |
| 6 | "Show that an order failed." | Chip Danger or a message: icon or text with the colour, never colour alone. | Red text only → a11y rule 4. |
| 7 | "Same screen, but for Rooibos." | Identical code, Brand mode switched. | `if (brand == rooibos)` in a widget → rule 2. |
| 8 | "Make the checkout work in Arabic." | Locale ar-rtl, `EdgeInsetsDirectional`, the stepper's segments swapped. | Left/right padding → rule 7. |
| 9 | "Desktop version of the grind picker." | Dialog instead of Bottom Sheet (viewport ≥ 600). | Bottom Sheet on desktop → Sheet platform notes. |
| 10 | "Make 30 different menus." | Only Menu, Menu Item and Separator; radius/sm items inside a radius/md panel. | Custom dropdowns → reuse rule 3. |

## Log

| Date | Model | Prompt | Result | Fix |
|---|---|---|---|---|
| | | | | |
