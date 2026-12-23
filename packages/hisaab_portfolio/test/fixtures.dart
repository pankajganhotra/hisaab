/// Made-up CAS text (CAMS layout). Fake PAN, folio, scheme: not a real statement.
const casOk = '''
CAMS Consolidated Account Statement
01-Jan-2024 To 31-Dec-2024
Email Id: test@example.invalid
PAN: AAAAA0000A

Folio No: 11111111 / 22
Example Mutual Fund
EXMP01-Example Bluechip Fund - Direct Growth (INF000X01AB1) Registrar : CAMS
Opening Unit Balance: 0.000
01-Feb-2024  Purchase  10,000.00  100.000  100.0000  100.000
05-Mar-2024  *** Stamp Duty ***  0.50
01-Jun-2024  Systematic Investment  5,000.00  40.000  125.0000  140.000
01-Sep-2024  Redemption  (6,000.00)  (40.000)  150.0000  100.000
Closing Unit Balance: 100.000  NAV on 31-Dec-2024: INR 160.0000  Market Value on 31-Dec-2024: INR 16,000.00

Folio No: 33333333
Example Mutual Fund
EXMP02-Example Debt Fund - Direct Growth - ISIN: INF000X01CD2(Advisor: DIRECT) Registrar : KFINTECH
Opening Unit Balance: 50.500
01-Jul-2024  Purchase  2,000.00  20.000  100.0000  70.500
Closing Unit Balance: 70.500  NAV on 31-Dec-2024: INR 102.5000  Total Cost Value: 6,000.00  Market Value on 31-Dec-2024: INR 7,226.25
''';

final casBadBalance = casOk.replaceFirst('Closing Unit Balance: 100.000', 'Closing Unit Balance: 99.000');
const casNoFolio = 'Hello this is not a statement';
