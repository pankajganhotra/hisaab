import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab_portfolio/hisaab_portfolio.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hisaab/portfolio/cas_store.dart';
import 'package:hisaab/ui/holdings_screen.dart';
import 'package:hisaab/ui/returns_screen.dart';

CasStatement stmt({int opening = 0}) => CasStatement(DateTime(2025, 1, 1), DateTime(2025, 12, 31), [
  CasHolding(
    folio: '123', isin: 'INF000A01012', name: 'Example Flexi Fund', openingUnitsMilli: opening,
    closingUnitsMilli: 100000, statementNavE4: 120000, statementValue: 1200000,
    transactions: [
      CasTxn(date: DateTime(2025, 1, 10), type: TxnType.purchase, amount: 1000000, unitsMilli: 100000, navE4: 100000),
    ],
  ),
]);

void main() {
  test('statement survives the JSON round trip', () {
    final back = statementFromJson(statementToJson(stmt()));
    expect(statementToJson(back), statementToJson(stmt()));
  });

  Widget wrap(PortfolioData d) => MaterialApp(home: ReturnsScreen(d));

  testWidgets('returns shown when cost is known', (t) async {
    await t.binding.setSurfaceSize(const Size(390, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final s = stmt();
    await t.pumpWidget(wrap(PortfolioData(s, valuePositions(s, {}), null, false)));
    expect(find.text('Put in'), findsOneWidget);
    expect(find.text('Yearly return (XIRR)'), findsOneWidget);
    expect(find.textContaining('Not investment advice'), findsOneWidget);
  });

  testWidgets('no return numbers when cost is unknown', (t) async {
    final s = stmt(opening: 5000);
    await t.pumpWidget(wrap(PortfolioData(s, valuePositions(s, {}), null, false)));
    expect(find.text('Put in'), findsNothing);
    expect(find.textContaining('not in it'), findsOneWidget);
  });
}
