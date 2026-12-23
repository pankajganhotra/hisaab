# hisaab_portfolio

Pure Dart portfolio engine for Hisaab, next to `hisaab_engine` (money is `int` paise, units are milli-units, NAV is 1/10000 rupee).

- `parseCas(text)`: CAMS/KFintech detailed CAS **text** (the app extracts it from the PDF). All or nothing: every line, running balance, closing units and value = units × NAV must check out, else `CasImport.fail` with a reason and no statement. PAN, e-mail and holder name are never read.
- `parseAmfiNav(text)`: AMFI `NAVAll.txt` → NAV by ISIN, with a fund bucket from the category heading.
- `valuePositions`, `holdingXirr`, `portfolioXirr`: XIRR is null when cost is unknown (units held before the statement starts).
- `xirr`, `allocate` (bp sum to 10000), `overlapBp` / `overlapPairs` / `stockExposure`.
- `FixedDeposit`, `RecurringDeposit` (→ engine `AssetInput`), loans via engine `LoanInput`; `netWorthSeries` over `monthEnds`.

Fixtures are made up. Never commit a real statement. Check: `dart pub get && dart analyze --fatal-infos && dart test`
- XIRR ignores `*** Stamp Duty ***` lines (a few paise per purchase) and treats dividend reinvestments as units only, not cash.
