# Hisaab Cashflow Engine Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A pure Dart package, `hisaab_engine`, that computes every number Hisaab shows: pay cycles, expected income, commitments due, yearly set-asides, the monthly allowance, safe-to-spend today, the overspend limit and state, the salary-day split, overspend recovery, EMI/loan and RD maths, and late-salary alerts.

**Architecture:** Plain Dart, no Flutter and no I/O: immutable input models in, result values out, so every formula is unit-tested and the app (later plans) only renders results. Money is always `int` paise. Dates are `DateTime` at local midnight (date-only); the engine never reads the clock, callers pass `today`.

**Tech Stack:** Dart SDK `^3.14.0`, `package:test`, `package:lints`. No other dependencies.

**Spec:** Hisaab plan doc, https://claude.ai/artifact/NfFq9A8JKjHycQabV26DcR (sections "Income and salary management", "How the monthly cashflow and allowance are calculated", "Data model"). Owner approved 2026-12-20 with defaults: emergency floor = 3 months of commitments, free tier 20 voice logs/month.

## Global Constraints

- Repo `hisaab` (private, GitHub `pankajganhotra/hisaab`), package at `packages/hisaab_engine/`; the Flutter app comes later at `app/` (same layout as lifafa).
- Money is `int` paise everywhere. No `double` in any public signature except interest rates (`double annualRatePct`).
- Formulas (verbatim from spec): Allowance = Income − Commitments(month) − Σ YearlyCost/12 − SavingsTarget; SafeToday = (Allowance − SpentSoFar) / DaysLeft.
- Amber at ≥ 80% of allowance spent, or when today's pace overshoots by cycle end; red once spent > allowance.
- Overspend limit = liquid savings above the emergency floor; never past the floor. Default floor = 3 × monthly commitments.
- Overspend recovery spread over 1 to 3 cycles, user's choice.
- Irregular income counts the lowest of the last 3 cycles until it arrives.
- Budget month = pay cycle: payday to the day before next payday. Payday on Saturday/Sunday/holiday moves to the previous working day. Payday 29–31 in a shorter month = that month's last day.
- Late salary = not received 2 days after the expected day.
- Commitments over 50% of income triggers a warning.
- No rounding may lose or invent a paisa: split parts always sum to the input.
- Commits use the owner's personal identity (VM /etc/gitconfig default); never the Catalyst email.

## Review Focus

1. Payday 31 in February/April/June/September/November → cycle starts on that month's last day (test in Task 2).
2. Last day of a cycle (DaysLeft = 1) and a `today` outside the cycle → no division by zero; SafeToday uses DaysLeft ≥ 1 (Task 6).
3. Income below commitments (allowance negative) → plan reports a shortfall instead of a negative "safe to spend" (Tasks 5, 6, 8).
4. Commitments that start or end mid-cycle, and a yearly commitment due inside the cycle → counted exactly once (Task 4).
5. Variable income with fewer than 3 past cycles (0, 1 or 2) → lowest of what exists; none → 0 (Task 3).

---

### Task 1: Package scaffold and money helpers

**Files:**
- Create: `packages/hisaab_engine/pubspec.yaml`, `analysis_options.yaml`, `lib/hisaab_engine.dart` (exports), `lib/src/money.dart`
- Test: `packages/hisaab_engine/test/money_test.dart`

**Interfaces:**
- Produces: `typedef Paise = int;` `Paise rupeesToPaise(String input)` (accepts `"1,23,456.78"`, `"450"`, `"₹ 99.5"`; throws `FormatException` otherwise); `String formatInr(Paise p)` (Indian grouping, 2 decimals only when paise ≠ 0, minus sign before ₹); `List<Paise> splitEvenly(Paise total, int parts)` (remainder goes to the first parts, one paisa each).

- [ ] **Step 1: Write the failing tests**

```dart
test('parses rupees', () {
  expect(rupeesToPaise('1,23,456.78'), 12345678);
  expect(rupeesToPaise('450'), 45000);
  expect(rupeesToPaise('₹ 99.5'), 9950);
  expect(() => rupeesToPaise('abc'), throwsFormatException);
});
test('formats Indian grouping', () {
  expect(formatInr(12345678), '₹1,23,456.78');
  expect(formatInr(2200000), '₹22,000');
  expect(formatInr(-50000), '-₹500');
});
test('splitEvenly never loses a paisa', () {
  expect(splitEvenly(100, 3), [34, 33, 33]);
  expect(splitEvenly(100, 3).reduce((a, b) => a + b), 100);
});
```

- [ ] **Step 2: Run** `cd packages/hisaab_engine && dart pub get && dart test test/money_test.dart` — Expected: FAIL (undefined names).
- [ ] **Step 3: Implement** the three functions in `lib/src/money.dart`; pubspec `name: hisaab_engine`, `environment: sdk: ^3.14.0`, dev deps `test`, `lints`.
- [ ] **Step 4: Run** `dart test test/money_test.dart && dart analyze` — Expected: all pass, no issues.
- [ ] **Step 5: Commit** `git add packages/hisaab_engine && git commit -m "hisaab_engine: scaffold + money helpers"`

### Task 2: Pay cycles

**Files:**
- Create: `lib/src/pay_cycle.dart`
- Test: `test/pay_cycle_test.dart`

**Interfaces:**
- Produces: `class PayCycle { final DateTime start; final DateTime end; int get days; int daysLeft(DateTime today); bool contains(DateTime d); }` (end inclusive; `daysLeft` counts today, clamped to 1..days; a `today` before start returns `days`).
  `DateTime paydayIn(int year, int month, int payday, {Set<DateTime> holidays = const {}})` (clamp 29–31 to month end, then step back over Sat/Sun/holidays).
  `PayCycle cycleFor(DateTime date, {required int payday, Set<DateTime> holidays = const {}})`.

- [ ] **Step 1: Write the failing tests**

```dart
test('payday 31 in February clamps to the 28th', () {
  expect(paydayIn(2027, 2, 31), DateTime(2027, 2, 26)); // 28 Feb 2027 is Sunday -> Friday 26
});
test('cycle runs payday to the day before next payday', () {
  final c = cycleFor(DateTime(2027, 1, 10), payday: 7);
  expect(c.start, DateTime(2027, 1, 7));
  expect(c.end, DateTime(2027, 2, 4)); // 7 Feb 2027 is Sunday -> payday Fri 5 Feb
});
test('holiday moves payday back', () {
  expect(paydayIn(2027, 1, 26, holidays: {DateTime(2027, 1, 26)}), DateTime(2027, 1, 25));
});
test('daysLeft counts today and never hits zero', () {
  final c = cycleFor(DateTime(2027, 1, 10), payday: 7);
  expect(c.daysLeft(c.end), 1);
  expect(c.daysLeft(c.end.add(const Duration(days: 5))), 1);
});
```

- [ ] **Step 2: Run** `dart test test/pay_cycle_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement** in `lib/src/pay_cycle.dart`; use calendar-date arithmetic (`DateTime(y, m, d)`), never `Duration(hours: 24)` sums, so DST-free.
- [ ] **Step 4: Run** the test — Expected: PASS.
- [ ] **Step 5: Commit** `"hisaab_engine: pay cycles"`

### Task 3: Income sources and expected income

**Files:**
- Create: `lib/src/income.dart`
- Test: `test/income_test.dart`

**Interfaces:**
- Consumes: `PayCycle` (Task 2).
- Produces: `enum IncomeKind { salary, side, freelance, rent, interest, bonus }`; `class IncomeSource { final String id; final String name; final IncomeKind kind; final bool variable; final Paise expected; final int expectedDay; final DateTime effectiveFrom; final SalaryBreakdown? breakdown; }`; `class SalaryBreakdown { final Paise gross, pf, professionalTax, tds, other; Paise get net; }`;
  `Paise expectedIncome(List<IncomeSource> sources, PayCycle cycle, {Map<String, List<Paise>> pastActuals = const {}})` (fixed: `expected` if `effectiveFrom` ≤ cycle.end, latest effective version per `id` wins; variable: min of the last 3 entries of `pastActuals[id]`, 0 when empty).

- [ ] **Step 1: Write the failing tests**

```dart
test('fixed salary counts in full; variable counts the lowest of last 3', () {
  final c = cycleFor(DateTime(2027, 1, 10), payday: 7);
  final salary = IncomeSource(id: 's', name: 'Salary', kind: IncomeKind.salary, variable: false, expected: 8000000, expectedDay: 7, effectiveFrom: DateTime(2026, 1, 1));
  final free = IncomeSource(id: 'f', name: 'Freelance', kind: IncomeKind.freelance, variable: true, expected: 0, expectedDay: 15, effectiveFrom: DateTime(2026, 1, 1));
  expect(expectedIncome([salary, free], c, pastActuals: {'f': [2000000, 900000, 1500000, 3000000]}), 8000000 + 900000);
});
test('variable with no history counts zero; fewer than 3 uses what exists', () { /* [] -> 0, [500000] -> 500000 */ });
test('a hike effective next month does not change this cycle', () { /* two IncomeSource versions, same id, later effectiveFrom > cycle.end */ });
test('salary breakdown net = gross - deductions', () {
  expect(SalaryBreakdown(gross: 10000000, pf: 180000, professionalTax: 20000, tds: 800000, other: 0).net, 9000000);
});
```

- [ ] **Step 2: Run** — FAIL. **Step 3: Implement.** **Step 4: Run** — PASS. **Step 5: Commit** `"hisaab_engine: income sources"`

### Task 4: Commitments, dues and yearly set-asides

**Files:**
- Create: `lib/src/commitments.dart`
- Test: `test/commitments_test.dart`

**Interfaces:**
- Consumes: `PayCycle`.
- Produces: `enum CommitmentKind { emi, rd, sip, premium, rent, subscription, yearly }`; `class Commitment { final String id; final CommitmentKind kind; final Paise amount; final int? monthlyDay; final DateTime? yearlyDate; final DateTime start; final DateTime? end; bool get isYearly; }` (exactly one of `monthlyDay`/`yearlyDate`);
  `class Due { final Commitment commitment; final DateTime date; }`;
  `List<Due> duesIn(PayCycle cycle, List<Commitment> all)` (monthly: the one date in the cycle with that day, clamped to month end, if within start..end; yearly: only if its date falls in the cycle — yearly ones are paid from the set-aside bucket, see Task 5);
  `Paise monthlySetAside(Commitment yearly)` = `(amount + 11) ~/ 12` (rounds up so the bucket is never short).

- [ ] **Step 1: Write the failing tests**

```dart
test('monthly commitment due once per cycle, respecting start and end', () { /* cases listed below */ });
test('yearly premium appears only in the cycle containing its date', () {});
test('set-aside rounds up: 24,000 -> 2,000; 1,000.01 -> 83.34', () {
  expect(monthlySetAside(Commitment(id: 'p', kind: CommitmentKind.premium, amount: 2400000, yearlyDate: DateTime(2027, 3, 15), start: DateTime(2026, 1, 1))), 200000);
  expect(monthlySetAside(Commitment(id: 'q', kind: CommitmentKind.yearly, amount: 100001, yearlyDate: DateTime(2027, 3, 15), start: DateTime(2026, 1, 1))), 8334);
});
```

Write the first test with concrete cases: EMI `monthlyDay: 10` in the cycle 7 Jan–4 Feb 2027 → one `Due` on 10 Jan; same EMI with `end: DateTime(2026, 12, 31)` → none; with `start: DateTime(2027, 1, 20)` → none; `monthlyDay: 31` in a cycle 1–30 Apr → due 30 Apr.

- [ ] **Step 2: Run** — FAIL. **Step 3: Implement.** **Step 4: Run** — PASS. **Step 5: Commit** `"hisaab_engine: commitments and set-asides"`

### Task 5: Month plan (allowance)

**Files:**
- Create: `lib/src/plan.dart`, `test/fixtures.dart`
- Test: `test/plan_test.dart`

**Fixture:** `final c = cycleFor(DateTime(2027, 6, 1), payday: 1);` = 1–30 June 2027, exactly 30 days (1 Jul 2027 is a Thursday). Tasks 6, 7 and 10 reuse it; put it in `test/fixtures.dart` with the worked-example income and commitments (`salary80k`, `emi` 18,000 day 5, `rd` 5,000 day 10, `sip` 5,000 day 10, `rent` 15,000 day 1, `yearly60k` dated 15 Nov 2027).

**Interfaces:**
- Consumes: `expectedIncome`, `duesIn`, `monthlySetAside`.
- Produces: `class MonthPlan { final PayCycle cycle; final Paise income; final Paise commitments; final Paise setAsides; final Paise savingsTarget; final Paise allowance; bool get shortfall => allowance < 0; double get commitmentShare; bool get commitmentWarning => commitmentShare > 0.5; }`;
  `MonthPlan planCycle({required PayCycle cycle, required List<IncomeSource> income, required List<Commitment> commitments, required Paise savingsTarget, Map<String, List<Paise>> pastActuals = const {}})` (commitments = non-yearly dues in the cycle; setAsides = Σ monthlySetAside over yearly commitments active in the cycle).

- [ ] **Step 1: Write the failing test** — the spec's worked example:

```dart
test('worked example: allowance 22,000', () {
  // income 80,000; EMI 18,000 + RD 5,000 + SIP 5,000 + rent 15,000; yearly 60,000 (as one yearly commitment); savings 10,000
  final p = planCycle(cycle: c, income: [salary80k], commitments: [emi, rd, sip, rent, yearly60k], savingsTarget: 1000000);
  expect(p.allowance, 2200000);
  expect(p.setAsides, 500000);
  expect(p.commitmentWarning, true); // 43,000 + 5,000 of 80,000 = 60% (share counts commitments + set-asides)
});
test('income below commitments reports a shortfall', () { /* income 30,000 vs 43,000 -> shortfall true, allowance -1300000 - setAsides - savings */ });
```

- [ ] **Step 2–5:** run FAIL → implement → run PASS → commit `"hisaab_engine: month plan"`

### Task 6: Safe to spend, overspend limit and state

**Files:**
- Create: `lib/src/spend_state.dart`
- Test: `test/spend_state_test.dart`

**Interfaces:**
- Consumes: `MonthPlan`, `PayCycle.daysLeft`.
- Produces: `enum SpendLevel { green, amber, red }`; `class SpendState { final Paise safeToday; final SpendLevel level; final Paise overspent; final Paise headroom; }`;
  `Paise defaultEmergencyFloor(Paise monthlyCommitments)` = 3 × monthlyCommitments;
  `SpendState spendState({required MonthPlan plan, required Paise spent, required DateTime today, required Paise liquidSavings, required Paise emergencyFloor})`.
  Rules: `safeToday = max(0, (allowance − spent) ~/ daysLeft)`; `overspent = max(0, spent − allowance)`; `headroom = max(0, liquidSavings − emergencyFloor − overspent)`; red if spent > allowance or plan.shortfall; amber if spent ≥ 80% of allowance, or `spent / daysElapsed × cycle.days > allowance` (daysElapsed counts today, ≥ 1); else green.

- [ ] **Step 1: Write the failing tests**

```dart
test('worked example day 1: 22,000 over 30 days = 733.33/day', () { expect(s.safeToday, 73333); expect(s.level, SpendLevel.green); });
test('80% spent is amber', () {});
test('pace that overshoots is amber even under 80%', () { /* day 5 of 30, spent 6,000 of 22,000 -> projects 36,000 */ });
test('over allowance is red with headroom above the floor', () {
  // allowance 22,000, spent 25,000, liquid 1,80,000, floor 1,29,000 (3 x 43,000) -> overspent 3,000, headroom 48,000
  expect(s.level, SpendLevel.red); expect(s.overspent, 300000); expect(s.headroom, 4800000); expect(s.safeToday, 0);
});
test('last day of cycle divides by 1, not 0', () {});
```

- [ ] **Step 2–5:** FAIL → implement → PASS → commit `"hisaab_engine: spend state"`

### Task 7: Salary-day split and extra income

**Files:**
- Create: `lib/src/salary_split.dart`
- Test: `test/salary_split_test.dart`

**Interfaces:**
- Consumes: `MonthPlan`, `Due`, `Goal` (defined here: `class Goal { final String id; final String name; final Paise target; final DateTime targetDate; final Paise saved; Paise monthlyNeeded(DateTime today); }` — remaining ÷ whole cycles left, rounded up, ≥ 0).
- Produces: `enum SplitKind { commitment, setAside, savings, goal, allowance }`; `class SplitLine { final SplitKind kind; final String label; final Paise amount; }`; `class SalarySplit { final List<SplitLine> lines; final Paise shortfall; }`;
  `SalarySplit splitSalary({required Paise received, required MonthPlan plan, required List<Due> dues, required List<Goal> goals, required DateTime today})` — order: commitments, set-asides, savings target, goals, remainder = allowance line. If `received` runs out, later lines get what's left and `shortfall` = unfunded amount. Lines always sum to `received`.
  `enum ExtraUse { allowance, save, prepayLoan, split }` is a UI choice; the engine only provides `List<Paise> splitExtra(Paise amount, List<int> percents)` (percents sum to 100; remainder to the first part).

- [ ] **Step 1: Write the failing tests** — worked example 80,000 → lines EMI 18,000, RD 5,000, SIP 5,000, rent 15,000, set-aside 5,000, savings 10,000, allowance 22,000; a 40,000 salary → allowance 0, shortfall 40,000 on the right lines; `splitExtra(1000001, [50, 30, 20])` sums to 1000001.
- [ ] **Step 2–5:** FAIL → implement → PASS → commit `"hisaab_engine: salary split"`

### Task 8: Overspend recovery and late salary

**Files:**
- Create: `lib/src/recovery.dart`
- Test: `test/recovery_test.dart`

**Interfaces:**
- Produces: `List<Paise> recoverySchedule(Paise overspent, int cycles)` (cycles 1..3, else `ArgumentError`; uses `splitEvenly`);
  `bool salaryLate({required DateTime expected, required DateTime today, required bool received})` (late when !received and today ≥ expected + 2 days);
  `int daysCovered({required Paise balance, required Paise commitmentsPerCycle, required int cycleDays})` (balance ÷ daily commitments, floor; 0 commitments → 9999).

- [ ] **Step 1: Write the failing tests** — `recoverySchedule(300000, 3) == [100000, 100000, 100000]`, `(100000, 3) == [33334, 33333, 33333]`, `(1, 4)` throws; late on expected+2, not on expected+1, never when received; `daysCovered(balance: 4300000, commitmentsPerCycle: 4300000, cycleDays: 30) == 30`.
- [ ] **Step 2–5:** FAIL → implement → PASS → commit `"hisaab_engine: recovery and late salary"`

### Task 9: Loans (EMI, amortisation) and RD maturity

**Files:**
- Create: `lib/src/loans.dart`
- Test: `test/loans_test.dart`

**Interfaces:**
- Produces: `Paise emi({required Paise principal, required double annualRatePct, required int months})` (standard reducing-balance EMI, rounded to nearest paisa; 0% → principal ÷ months rounded up);
  `Paise outstandingAfter({required Paise principal, required double annualRatePct, required int months, required int paid})`;
  `Paise rdMaturity({required Paise monthly, required double annualRatePct, required int months})` (Indian bank convention: each instalment compounds quarterly for its remaining term; sum, rounded to nearest paisa).

- [ ] **Step 1: Write the failing tests** (values computed independently)

```dart
test('EMI 10 lakh, 9%, 20 years', () => expect(emi(principal: 100000000, annualRatePct: 9, months: 240), 899726));
test('outstanding after 12 EMIs', () => expect(outstandingAfter(principal: 100000000, annualRatePct: 9, months: 240, paid: 12), closeTo(98127290, 100)));
test('RD 5,000/month, 7%, 12 months', () => expect(rdMaturity(monthly: 500000, annualRatePct: 7, months: 12), closeTo(6231066, 2)));
test('zero rate EMI', () => expect(emi(principal: 100000, annualRatePct: 0, months: 3), 33334));
```

- [ ] **Step 2–5:** FAIL → implement (doubles internally only, round once at the end) → PASS → commit `"hisaab_engine: loans and RD"`

### Task 10: Public API, CI and README

**Files:**
- Modify: `lib/hisaab_engine.dart` (export every `src/` file)
- Create: `.github/workflows/engine.yml` (on push/PR touching `packages/hisaab_engine/**`: `dart-lang/setup-dart`, `dart pub get`, `dart analyze --fatal-infos`, `dart test`), `packages/hisaab_engine/README.md` (one paragraph + the two formulas + the worked example)
- Test: `test/api_test.dart`

- [ ] **Step 1: Write the failing test** — imports only `package:hisaab_engine/hisaab_engine.dart` and runs the worked example end to end: `cycleFor` → `planCycle` → `spendState` → `splitSalary`, asserting allowance 2200000, safeToday 73333, split lines sum to 8000000.
- [ ] **Step 2: Run** — FAIL until exports exist. **Step 3:** add exports, workflow, README. **Step 4:** `dart analyze --fatal-infos && dart test` — all pass. **Step 5: Commit** `"hisaab_engine: public API + CI"` and push the branch; open a PR (repo private: if Actions billing blocks CI, the PR states local results instead).

---

## Follow-up plans (one each, after this engine merges)

1. **Storage** — drift + SQLCipher schema for the 7 tables in the spec's data model; repositories mapping rows to engine models; Keystore key; app lock.
2. **App shell + logging** — Flutter app on `tvc_core` (TVC-78 mobile standard): Home (safe to spend, state colour), Add (tap), Income & salary day split, Commitments, Goals, Plan the cycle; local reminders.
3. **Voice logging** — on-device speech-to-text, Firebase AI Logic (Gemini Flash) parse to a transaction or commitment, offline rule parser, 20/month free cap.
4. **Analytics + insights** — charts on device; v1.1 "where to save" report from category totals only.
5. **Billing + launch** — Play Billing (Pro ₹99/month, ₹599/year), data safety, privacy policy on tvc-core, store listing, `in.co.thevibecoder.hisaab`.
