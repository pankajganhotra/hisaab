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

## Finance UI references reviewed (TVC-144, 2026-12-23)
We looked at three private Flutter samples for ideas only, with no code or art reused: a wallet app, an accounting app and an expense manager. Between them they have a balance card, transaction rows and a horizontal row of bank cards. None of them has a category breakdown or a chart. Two patterns are worth adding. The rest are left out.

**Adopted, to build in TVC-146:**
1. **Dated list sections with a total on the right.** The header shows the period on the left and its net amount on the right (`Nov 2026 … +₹5,000`). Use this on Fund detail → Transactions and on any future activity list: group by month, newest first. Header: Inter 16 sp, weight 600, Ink. The total uses tabular figures and a sign (`+` money in, `−` money out), coloured Gain or Loss *and* signed, never colour alone. Header height is 48 dp, and it stays pinned while its group scrolls.
2. **Home ledger header collapses on scroll.** In the expanded state the 56 sp total stays as designed. After about 120 dp of scroll it shrinks to a 64 dp pinned bar showing `Net worth ₹12,34,567` (Inter 18 sp, weight 600, tabular) with the Neel double rule underneath. Use `SliverAppBar(pinned: true, expandedHeight: …)` with no stretch or bounce. With reduced motion on, swap the two states without animating the size.

**Transaction row spec (refines the current row; layout unchanged):** the left column has the kind (`SIP`, `Lump sum`, `Redeemed`, `Switch in`, `Switch out`) as `.t`, with the date, then `NAV ₹83.62` as `.s`. The right column has the signed amount as `.t` and units to 3 dp as `.s`. Money out (Redeemed, Switch out) gets a leading `−` and the Loss colour. Money in stays in Ink, because buying is neutral rather than a gain. Do not use arrow icons on rows; the sign carries direction. The minimum row height is 56 dp.

**Left out, and why:** we don't use the bank-card carousel, because Hisaab tracks holdings, not cards. We don't use a quick-action grid of round buttons (Transfer, Top-up and the like), because Hisaab moves no money and Add is a single sheet. We don't use brand-logo avatars on rows, because fund-house logos are trademarks and add clutter. We don't use red/green arrows as the only signal, because that fails colour-blind users. The category breakdown and charts were checked and the references have none, so Portfolio check → Mix (`check-mix`) stays as designed.
