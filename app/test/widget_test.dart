import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab/main.dart';
import 'package:hisaab/plan_store.dart';
import 'package:hisaab/ui/widgets.dart' show moneyText;

Future<void> setField(WidgetTester t, String row, String v) async {
  await t.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pump();
  await t.tap(find.byKey(Key(row)));
  await t.pumpAndSettle();
  await t.enterText(find.byKey(const Key('planField')), v);
  await t.tap(find.byKey(const Key('planSave')));
  await t.pumpAndSettle();
}

void main() {
  planFormTests();
  testWidgets('allowance and safe-to-spend follow the inputs', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: PlanScreen(today: DateTime(2027, 6, 1))),
    );
    await setField(tester, 'edit-income', '80000');
    await setField(tester, 'edit-fixed', '43000');
    await setField(tester, 'edit-savings', '10000');
    // 80,000 - 43,000 - 10,000 = 27,000 over 1-30 June (30 days) = 900/day
    expect(
      tester.widget<Text>(find.byKey(const Key('allowance'))).data,
      '₹27,000',
    );
    expect(
      moneyText(tester.widget<Text>(find.byKey(const Key('safeToday')))),
      '₹900',
    );
  });
  testWidgets('plan inputs are saved and come back', (tester) async {
    final store = MemoryPlanStore();
    await tester.pumpWidget(MaterialApp(home: PlanScreen(today: DateTime(2027, 6, 1), store: store)));
    await setField(tester, 'edit-income', '80000');
    await setField(tester, 'edit-payday', '5');
    expect(store.value!.income, 8000000);
    expect(store.value!.payday, 5);
    await tester.pumpWidget(MaterialApp(home: PlanScreen(key: UniqueKey(), today: DateTime(2027, 6, 1), store: store)));
    await tester.pumpAndSettle();
    expect(find.text('₹80,000'), findsWidgets);
  });
  testWidgets('fixed payments above income show a shortfall', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: PlanScreen(today: DateTime(2027, 6, 1))),
    );
    await setField(tester, 'edit-income', '30000');
    await setField(tester, 'edit-fixed', '43000');
    expect(find.text('Short this month'), findsOneWidget);
    expect(moneyText(tester.widget<Text>(find.byKey(const Key('safeToday')))), '₹0');
  });
}

void planFormTests() {
  testWidgets('plan form: empty, wrong and right', (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(home: PlanScreen(today: DateTime(2027, 6, 1))));
    await t.tap(find.byKey(const Key('edit-payday')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('planField')), '');
    await t.tap(find.byKey(const Key('planSave')));
    await t.pumpAndSettle();
    expect(find.text('Enter a day from 1 to 31'), findsOneWidget);
    await t.enterText(find.byKey(const Key('planField')), '45');
    await t.tap(find.byKey(const Key('planSave')));
    await t.pumpAndSettle();
    expect(find.text('Enter a day from 1 to 31'), findsOneWidget);
    await t.enterText(find.byKey(const Key('planField')), '5');
    await t.tap(find.byKey(const Key('planSave')));
    await t.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Day 5'), findsOneWidget);
  });
}
