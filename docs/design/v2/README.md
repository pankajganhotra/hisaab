# Hisaab v2 design (TVC-150, TVC-144)

Every v2 screen from the TVC-143 spec at 390 dp, light and dark: onboarding (welcome, app lock, first Home), Home / Net worth, Add sheet, CAS import with its error states, Holdings (and offline), fund detail, Portfolio check, Plan and Goals (list, detail, empty).

- `index.html`: live HTML mockups plus the token sheet. Open it in a browser; `?screen=<id>` shows one screen alone (`home`, `home-dark`, `cas-pick`, `cas-password`, `cas-wrong`, `cas-preview`, `cas-done`, `check-returns`, `check-mix`, `check-overlap`, `check-costs`, `plan`, `welcome`, `lock`, `home-empty`, `add`, `holdings`, `holdings-offline`, `fund`, `goals`, `goal`, `goals-empty`, `cas-unsupported`, `cas-unreadable`, `tokens`). Add `&dark=1` for the dark version of any screen; `shots/<id>--dark.png` holds each one.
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

## Added in TVC-144
- Onboarding is 2 steps plus a real empty Home: welcome (three promises the app keeps), app lock (device biometrics by default, honest that there is no "forgot PIN" email), then a ₹0 ledger with the double rule in Rule grey until there is money in it.
- Home gains a Goals block under "What you owe" (progress only); it opens Goals.
- Holdings: grouped by class, sorted by value. Gain uses an arrow icon plus colour. Stocks say "no live stock prices" (spec 2.3). Offline keeps the last NAV and names its date.
- Fund detail: value, gain on amount put in, NAV since purchase, XIRR, units (3 dp), NAV (4 dp), TER, linked SIP and goal, transactions with units.
- Goals: progress = Σ linked value × share. The monthly amount is arithmetic at the rate the user typed (spec 8.1: user-rate math only), with "not a forecast or advice" under it. Free shows the 2-goal limit plainly.
- Import errors: reprinted or MF Central CAS uses the spec's exact message; a statement with unreadable pages imports nothing rather than partial numbers.
- New icons in the sprite: search, target, finger, key, cloudoff, edit, userplus, wallet, coins, bank, receipt. Map to Material Symbols of the same names where they exist.
