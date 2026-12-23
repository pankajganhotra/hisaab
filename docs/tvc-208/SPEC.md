# Hisaab premium redesign spec (TVC-208, part of TVC-205)

Mock: `mock.html?s=home|add|plan|lock&dark=1&ts=2` (390 px; `ts` = text scale). Every "after" shot is rendered from it. Every "before" shot is the real app on main (b30c176), rendered by `app/tool/shots_test.dart` with the same seed figures. Re-shoot with `cd app && flutter test tool/shots_test.dart --update-goldens` (rename the outputs `after-*`) and compare 1:1.

## 1. Brief
- **Subject:** Hisaab, a private Android app for net worth, loans and a daily spending limit. Everything is typed by the user and stays on the phone.
- **Audience:** salaried Indians aged 28-45 who hold funds, EPF and a home loan and keep track in a spreadsheet.
- **One job for the first screen:** show **one number you can trust**, your net worth today, and show the sum that produces it.
- **Direction: "the certified figure".** *Hisaab* means a reckoning. Net worth is set the way a banknote or stamp paper sets its value: a large engraved-style figure on a fine **guilloché** (security-print) pattern in Neel, with the accountant's sum above it (own, minus owe, single rule) and a double rule closing it. The pattern says "this figure is real" without a badge. It keeps the v2 palette (Chalk, Ink, Neel) and Fraunces + Inter, so it reads as the same product.
- **Owner complaint, "boxy squares, rectangles":** the grey `You own`/`You owe` tiles and seven identical progress bars go. Structure now comes from type size, space and hairlines. Home has exactly **one** container, the Safe to spend panel, because it is a different thing (the Plan) from the ledger.

## 2. References (what we borrow)
1. **Banknote and stamp-paper security print** (guilloché rosettes): fine interference lines behind the value. Borrow: the pattern behind the hero figure and on the lock screen. We draw our own; nothing is copied.
2. **Copilot Money**, net worth screen: one calm line with no gridlines under the hero. Borrow: the 12-month chart, drawn as a line with a soft fade below and no axes.
3. **Monarch Money**, allocation: one stacked bar instead of a donut or many bars. Borrow: one 14 dp stacked bar, then the two largest classes as big figures and the rest as hairline rows (different sizes for different weights).
4. **Pill `capsule-look` branch (ours, TVC-202):** full-width capsule actions and no square buttons. Borrow: the capsule nav, capsule chips and the docked full-width capsule on every sheet.

## 3. Assets and licences
| Asset | Source | Licence | Where |
|---|---|---|---|
| Guilloché rosette | Drawn in code by us (`guil()` in mock.html: hypotrochoid bands) | Own work, no credit | `hisaab-guilloche.svg`, Drive `TVC-Backups/TVC-Assets/hisaab-tvc208-guilloche.svg` |
| Fraunces (display) | Google Fonts | SIL OFL 1.1 | bundle in `app/assets/fonts` |
| Inter (UI) | Google Fonts | SIL OFL 1.1 | bundle in `app/assets/fonts` |
| Icons | Material Symbols Rounded (in Flutter) | Apache-2.0 | no new package |

No photos, no stock art, no credits shown in the app. In Flutter the rosette is a `CustomPainter` (port `guil()`, same maths), not an image.

## 4. Plan
### Colours (v2 tokens, plus two new ones)
| Token | Light | Dark | Use |
|---|---|---|---|
| Chalk | `#F4F5F2` | `#101317` | ground |
| Paper | `#FFFFFF` | `#191D24` | sheets, nav |
| Ink | `#161A21` | `#ECEDEF` | text, single rule |
| Slate | `#545A64` | `#A3A9B3` | secondary text |
| Rule | `#DCDED9` | `#2B3038` | hairlines |
| Neel (the accent) | `#3A3DB0` | `#ABAEFF` | double rule, chart, Add, selected |
| Neel wash / Neel deep (new) | `#E9E9F7` / `#262886` | `#23264A` / `#C9CBFF` | Safe to spend panel only |
| Gain / Loss | `#17703F` / `#B3261E` | `#62C98E` / `#FF8A7F` | money direction, always with an arrow or sign |
| Class ramp seg1-7 | Neel to tint, then 2 greys | mirrored | stacked bar and dots only |

Contrast (WCAG): lowest text pair is Gain on Chalk at 5.6:1. Slate/Chalk 6.35, Neel deep/wash 10.1, white on Neel 8.5; dark Slate/ground 7.9, Loss/Paper 7.4, Ink on dark Neel 9.1. All pass AA.

### Type (sp, scales with system text size)
- Hero figure: Fraunces opsz 144, weight 500, **70**, tabular and lining figures, -2% tracking. The ₹ is Inter 500 at 30, raised (Fraunces has no good ₹). Cap the hero at 1.35× the text scale and set `softWrap: false` + `FittedBox(fit: scaleDown)`, so it never breaks inside a number (the current app splits `₹86,66,43 / 0` at 200%).
- Panel figure 46, class figures 30 (same face; ₹ in Inter at 0.62 em).
- Screen titles and section headings: Fraunces opsz 48, weight 500, 24 (wordmark 22, sheet title 30). Sentence case only.
- Body 16-18 Inter 400/500/600. Nothing below 16. No ALL CAPS, no middle dots, no em dashes in UI strings.

### Layout (390 dp, 20 dp gutter)
**Home** (`ui/home_screen.dart`), top to bottom:
1. Top bar 56: wordmark "Hisaab" (left), Lock icon button 48 (right; locks now). The Plan icon moves into the nav.
2. Hero, no container: "Net worth on 22 December" (Slate) → `You own ₹…` / `You owe − ₹…` rows (17, Slate label, Ink value) → 1 dp Ink rule → **hero figure** → Neel double rule (2 dp + 3 dp gap + 2 dp) → `↑ ₹1,42,430 since November` (Gain, arrow icon) → shield icon + "From 9 entries you typed. Nothing leaves this phone." (the count is the number of rows in the store). The guilloché sits behind the hero, centred at (290, 215) dp, radius 150, Neel at 16% (22% dark), faded by a radial mask so it never sits under body text at full strength.
3. **Safe to spend panel** (the one container): inset 12, radius 32, Neel wash, padding 22/20/22/24. "Safe to spend today" (600, Neel deep), figure 46, "₹22,000 for this pay cycle, 10 days left", round 48 dp chevron on Paper. Opens Plan. Show it only when plan inputs are saved; until then show one hairline row "Set up your plan to see what you can spend each day" (no panel).
4. "This year" heading + "Jan to Dec" (Slate) → line chart 150 dp tall, Neel 2.5 dp, fill fading 16% → 0, end dot 5 dp with a Chalk ring. Axis labels Jan / Jun / Dec only.
5. "What you own" + total right → stacked bar 14 dp, full radius, 3 dp gaps → **the two largest classes** side by side as big figures (dot + name 500, 30 sp figure, "33% of what you own"), split by a vertical hairline → the rest as hairline rows (56 dp min: dot, name, ₹, %). Sorted by value. No progress bars.
6. "What you owe" + total → loan rows, same row spec (add "EMI ₹x on the 5th" as a second line when the EMI is stored).
7. **Capsule nav**, floating: inset 16, bottom 20, height 68, Paper, shadow `0 10 30 / 14%` (dark: 1 dp Rule inset edge instead). Tabs Home and Plan (48 dp capsules, selected = Neel wash + Neel deep 600), then a Neel **Add** capsule (52 dp, + icon) on the right. Replaces the FAB and the app bar Plan icon.

**Add sheet** (`ui/add_sheet.dart`): full-height sheet from 72 dp, top radius 32, grab handle. "Add to your hisaab" (Fraunces 30). Kind is **one capsule chip group** (48 dp, wraps; Loan in Loss colour), not a two-step list. Selecting a kind shows the amount entry at once: label "Current value" ("Amount still owed" for a loan), big figure 54 on a 2 dp Neel underline, then the Name field as an underline field (hint "For example, HDFC Flexi Cap"), the EMI field for loans, the privacy note, and a docked full-width capsule "Save mutual fund" (56 dp; label follows the kind). Keep the current validation messages.

**Plan** (`plan_screen.dart`): title "Plan" in the top bar. Hero: "Safe to spend today", figure 70, single Ink rule, "₹22,000 for this pay cycle, 1 to 31 December. 10 days left." Then "How we got there": hairline rows 64 dp, each a label plus a right-aligned value with an edit pencil (tap opens a small sheet with one numeric field): Monthly income, Fixed payments, Savings target, Payday, then a bold total row "For this cycle". Footnote: "Arithmetic on the figures you typed. Not advice." **Persist the four inputs** (they are lost on exit today); Home reads them for the panel.

**Lock** (`ui/lock_gate.dart`): Chalk ground, the guilloché rosette centred (radius 175, 5 rings), "Hisaab" Fraunces 52 over its centre, "Locked. Use your fingerprint, face or phone PIN to open your figures." (Slate), docked capsule "Unlock". It uses the existing `local_auth` call; **add no permission prompt or permission screen** (the app asks for no runtime permissions today; keep it that way).

### The one bold element
The certified figure: the guilloché, the hero number and the Neel double rule. Everything else is quiet.

### Motion
One moment: on open, the double rule draws left to right in 500 ms (`Curves.easeOutExpo`, 250 ms delay). Nothing loops; the guilloché is static. When `MediaQuery.disableAnimations` is true, show it at rest.

## 5. Build notes for Engineering
- Replace `app/lib/ui/theme.dart` with tokens from `docs/design/v2/hisaab_theme.dart`, adding `neelWash`, `neelDeep` and the 7-step class ramp to `HisaabColors`. Buttons, chips and the nav use `StadiumBorder`; min height 48 (52 Add, 56 docked).
- Bundle Fraunces (variable, opsz) and Inter; turn on `FontFeature.tabularFigures()` for every money style.
- New widgets: `Guilloche` (CustomPainter, `RepaintBoundary`, painted once), `LedgerTotal` (sum rows + rule + figure + double rule), `ClassBar`, `MoneyRow`, `CapsuleNav`, `SafePanel`.
- Data: everything Home shows already exists in `HomeData` (worth, byClass, trend). The entry count comes from the assets and loans tables. Change line: compare to the previous month in `trend` and name that month ("since November"), not "last month".
- Test keys `netWorth`, `own`, `owe`, `change`, `allowance`, `safeToday`, `name`, `value`, `emi`, `save`, `addLoan` must stay (tests use them).
- Keep `app/tool/shots_test.dart` working and add `add`, `plan` and `lock` cases.

## 6. Accessibility gates
- 200% text (`ts=2` shots): the sum rows stack (label above value), the hero figure stays on one line (capped scale, scale-down fit), the big two classes stack, nav labels hide (icons keep tooltips and semantics), the nav sits under the content instead of floating over it.
- Semantics: the hero is one node, "Net worth ₹86,66,430, up ₹1,42,430 since November". The chart has a sentence label (first and last value). The bar is one node listing each class and its %. Tap targets ≥ 48 dp.
- Gain/Loss always come with an arrow or a sign, never colour alone.
- Light and dark both ship and follow the system setting.

## 7. Content
Figures in the shots are the test seed (`app/tool/shots_test.dart`), the same set as the TVC-150 mock. Plan figures are the engine README worked example (income ₹80,000, fixed ₹48,000, savings ₹10,000 → ₹22,000 per cycle); ₹2,200 a day = ₹22,000 over the 10 days left on 22 Dec with nothing spent. No invented stats, no reviews, no "recommend", "best fund" or "switch".

## 8. Proof
- Before (real app, main b30c176): `before-light-home.png`, `before-dark-home.png`, `before-light-home-200.png`.
- After: `after-{light,dark}-{home,add,plan,lock}.png`, `after-{light,dark}-home-full.png`, `after-{light,dark}-home-200.png`.
- Side by side: `compare-light-home.jpg`, `compare-dark-home.jpg`, `compare-light-home-200.jpg`.
- Mock renders with zero console errors (Playwright, Chromium 1148, reduced motion).
