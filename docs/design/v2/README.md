# Hisaab v2 design (TVC-150)

Screens 1 (Home / Net worth), 3 (CAS import), 5 (Portfolio check) and 6 (Plan) from the TVC-143 spec, at 390 dp.

- `index.html`: live HTML mockups plus the token sheet. Open it in a browser; `?screen=<id>` shows one screen alone (`home`, `home-dark`, `cas-pick`, `cas-password`, `cas-wrong`, `cas-preview`, `cas-done`, `check-returns`, `check-mix`, `check-overlap`, `check-costs`, `plan`, `tokens`).
- `shots/`: 390 dp renders (2x) of each screen, the 1440 overview and the token sheet.
- `hisaab_theme.dart`: the tokens as Flutter `ThemeData` + `HisaabColors` extension + `HisaabSize`. Passes `flutter analyze`. Replace `app/lib/ui/theme.dart` with it and bundle Fraunces and Inter (both OFL).
- `BRIEF.md`: brief, Play review pain points, 3 references, palette, type, the one bold element and copy rules.

All figures in the mockups are invented examples that add up (own − owe = net worth; Plan reproduces the engine README example, ₹733.33 a day).

## Build notes for Engineering
- The one bold element is the Home ledger total: own, owe, a 1 dp Ink rule, the 56 sp Fraunces total, then a Neel double rule. Keep everything else quiet.
- Member switcher is a horizontally scrolling chip row; the clipped last chip is intentional.
- Portfolio check footer "Facts from your data. Not investment advice." is pinned above the nav bar on every tab, not part of the scroll.
- Fund lists sort by value, never by return. No "switch", "exit", "best fund", "recommend", "underperform" in any string.
- Money: int paise to `₹12,34,567` (Indian grouping), tabular figures. Negative uses the true minus sign.
