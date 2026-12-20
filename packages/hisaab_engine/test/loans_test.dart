import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:test/test.dart';

void main() {
  test('EMI 10 lakh, 9%, 20 years', () => expect(emi(principal: 100000000, annualRatePct: 9, months: 240), 899726));
  test('outstanding after 12 EMIs', () => expect(outstandingAfter(principal: 100000000, annualRatePct: 9, months: 240, paid: 12), closeTo(98127290, 100)));
  test('outstanding after the last EMI is zero, never negative', () {
    expect(outstandingAfter(principal: 100000000, annualRatePct: 9, months: 240, paid: 240), 0);
    expect(outstandingAfter(principal: 100000, annualRatePct: 0, months: 3, paid: 3), 0);
  });
  test('RD 5,000/month, 7%, 12 months', () => expect(rdMaturity(monthly: 500000, annualRatePct: 7, months: 12), closeTo(6231066, 2)));
  test('zero rate EMI', () => expect(emi(principal: 100000, annualRatePct: 0, months: 3), 33334));
  test('bad input is refused', () => expect(() => emi(principal: 100, annualRatePct: 9, months: 0), throwsArgumentError));
}
