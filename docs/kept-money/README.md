# Kept Money: the six screens (TVC-146)

These are renders of the real screens merged in PR #15 (commit 49c793f). They came from the Shots workflow, run 51724112658, at 390 dp with seed data. They are the reference for TVC-146. The code on main is the spec. Read the tokens from `app/lib/ui/theme.dart`, not from these pictures.

| Screen | Dark | Light | Code |
|---|---|---|---|
| Home | home-dark.png | home-light.png | ui/home_screen.dart |
| Investments (Mutual funds) | funds-dark.png | funds-light.png | ui/holdings_screen.dart |
| Fund | fund-dark.png | fund-light.png | ui/fund_screen.dart |
| Import | import-dark.png | import-light.png | ui/cas_import_screen.dart |
| Plan | plan-dark.png | plan-light.png | plan_screen.dart |
| Add | add-dark.png | add-light.png | ui/add_sheet.dart |

Returns and Lock are included as after-*-returns.png and after-*-lock.png.

## Language to reuse for goals and onboarding
- One hero per screen: a 3/4 gold arc around one big figure, with a quiet label above it and the date or context below.
- Content sits in a single rounded near-black panel with list rows: label and sub-label on the left, the figure on the right, gain in green and loss in red.
- Gold is the only accent. It marks the primary button, the selected chip and the active nav pill.
- The capsule nav has Home, Investments, Plan and an Add pill.
- Copy states facts only and ends with a "Not advice" footer wherever figures are derived.

## Fixes to make while building
1. Add sheet: the title "What do you want to add?" scrolls under the drag handle, so the shot shows only "add?". Pin the title, or keep the sheet at full height on open.
2. Fund: a faint clipped text sits above the title at the top edge. Give the back or app bar a solid background, or drop it.
