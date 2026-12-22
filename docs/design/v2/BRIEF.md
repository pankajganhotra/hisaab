# Hisaab v2 design brief (TVC-150)

## Brief
- **Subject:** Hisaab v2, a private Android app that answers four questions: what do I own, what do I owe, how is it doing, what can I spend today.
- **Audience:** salaried Indians aged 28 to 45 who hold mutual funds, EPF and a home loan and track them in a spreadsheet or across 3 apps. Often they also look after a spouse's or parent's money.
- **The one job:** show the whole family's net worth and today's spending limit in one honest screen, with nothing to sync and nothing for sale.
- **Direction: "the ledger total."** *Hisaab* means reckoning the accounts. The screens read like a clean, modern account book: rows and hairline rules instead of stacked cards, figures in tabular numerals, and one accountant's mark. It is not cream paper and red cloth (that's the default AI look); the ground is a cool chalk white and the accent is *neel*, Indian indigo.

## Pain points from the latest 100 Play reviews of each app (fetched 2026-12-22 with google-play-scraper, lang en, country IN)
| App (Play id) | Avg of last 100 | 1-3★ | What users complain about | Our answer |
|---|---|---|---|---|
| Dezerv (com.dezerv) | 3.90 | 23 | "servers not reachable", OTP never arrives when linking, sync errors; ads with return claims; asked for "a graph of total value over time" | No linking: the user picks a CAS file. The net worth trend is on Home. No return claims. |
| INDmoney (in.indwealth) | 3.90 | 26 | Cluttered F&O/UPI screens, "UI not user-friendly", unexpected charges | Home shows only wealth. Costs tab puts fees in ₹. |
| Kuvera by CRED | 3.38 | 44 | UI "destroyed after the takeover", login/OTP failures, can't see categories | No login, only an app lock. Mix tab shows category, market cap and sector. |
| ET Money (com.smartspends) | 3.36 | 46 | "To view my investment I need to click 6 times", "too many nudges to use their Smart plan", paid features locked | Net worth is the first thing you see, with 0 taps. No nudges anywhere. |
| Fold (money.fold.marble) | 4.08 | 25 | Bank fetch fails, "no option to add an RD manually", wants shared/family views, UI "trying too hard to be trendy" | Manual RD/FD/EPF in the Add sheet. Member switcher on Home. A quiet UI. |

## References (one line each on what to borrow)
Mobbin needs a paid login, so these come from the apps' public store pages and product sites.
1. **Copilot Money** (net worth and investments screens): one calm line chart with no gridlines, a scrub label and the range switch under it. Borrow: the trend chart on Home and in Returns.
2. **Wise** (transfer quote and fees): fees spelled out in currency inside plain sentences, never hidden in a percentage. Borrow: the Costs tab ("₹38,420 a year") and the CAS preview's plain summary.
3. **Monarch Money** (investments allocation): one stacked horizontal bar plus a list with values, instead of a donut. Borrow: the Mix tab and the asset-class rows on Home.

## Plan
- **Colours (6 named):** Chalk (ground), Ink (text), Neel (the only accent), Gain, Loss, Due. Paper (white surface), Slate (Ink at 68%) and Rule (Ink at 12%) are tints of these, not new colours.
- **Type:** Fraunces (display: hero figures and screen titles only) and Inter (everything else, tabular numerals for money). Every style is 16 sp or larger.
- **Layout:** 390 dp, 20 dp gutter, 4 dp grid. Thumb-first: bottom bar with a raised centre Add, pinned action bars in flows.
- **The ONE bold element:** the Home total is set as a ledger sum. "You own" and "You owe" sit above a single rule, the net worth figure is 56 sp Fraunces, and it is closed by an accountant's **double rule** in Neel. Every other screen stays quiet; Plan's ₹733 reuses only the single rule.
- **Motion (for Engineering):** on first open of the month, the double rule draws left to right in 350 ms (emphasized decelerate) after the total counts up once. Nothing loops. Reduced motion shows both at rest.
- **Copy rules:** no "recommend", "switch", "exit", "best fund", "underperform". Fund lists are sorted by value, never by return. No middle dots or em dashes in UI strings.
