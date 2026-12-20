# hisaab_engine

Pure Dart cashflow engine for Hisaab: every number the app shows, with no Flutter and no I/O. Money is `int` paise; dates are date-only and the engine never reads the clock (callers pass `today`). The budget month is the pay cycle, from payday to the day before the next payday (a weekend or holiday payday moves to the previous working day).

- **Allowance** = Income − Commitments(month) − Σ YearlyCost/12 − SavingsTarget
- **SafeToday** = (Allowance − SpentSoFar) / DaysLeft

Worked example: income ₹80,000; EMI ₹18,000 + RD ₹5,000 + SIP ₹5,000 + rent ₹15,000; yearly costs ₹60,000 (₹5,000/month); savings ₹10,000 → allowance ₹22,000, or ₹733.33 a day over a 30-day cycle.

Check: `dart pub get && dart analyze --fatal-infos && dart test`
