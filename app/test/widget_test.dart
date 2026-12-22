import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab/main.dart';

void main() {
  testWidgets('allowance and safe-to-spend follow the inputs', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: PlanScreen(today: DateTime(2027, 6, 1))),
    );
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '80000');
    await tester.enterText(fields.at(1), '43000');
    await tester.enterText(fields.at(2), '10000');
    await tester.pump();
    // 80,000 - 43,000 - 10,000 = 27,000 over 1-30 June (30 days) = 900/day
    expect(
      tester.widget<Text>(find.byKey(const Key('allowance'))).data,
      '₹27,000',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('safeToday'))).data,
      '₹900',
    );
  });
  testWidgets('fixed payments above income show a shortfall', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: PlanScreen(today: DateTime(2027, 6, 1))),
    );
    await tester.enterText(find.byType(TextField).at(0), '30000');
    await tester.enterText(find.byType(TextField).at(1), '43000');
    await tester.pump();
    expect(find.text('Short this month'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('safeToday'))).data, '₹0');
  });
}
