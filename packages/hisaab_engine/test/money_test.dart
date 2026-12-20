import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:test/test.dart';

void main() {
  test('parses rupees', () {
    expect(rupeesToPaise('1,23,456.78'), 12345678);
    expect(rupeesToPaise('450'), 45000);
    expect(rupeesToPaise('₹ 99.5'), 9950);
    expect(() => rupeesToPaise('abc'), throwsFormatException);
    expect(() => rupeesToPaise('1.234'), throwsFormatException);
  });
  test('formats Indian grouping', () {
    expect(formatInr(12345678), '₹1,23,456.78');
    expect(formatInr(2200000), '₹22,000');
    expect(formatInr(-50000), '-₹500');
    expect(formatInr(5), '₹0.05');
  });
  test('splitEvenly never loses a paisa', () {
    expect(splitEvenly(100, 3), [34, 33, 33]);
    expect(splitEvenly(100, 3).reduce((a, b) => a + b), 100);
  });
}
